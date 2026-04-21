import cv2
import numpy as np
import os
import shutil

script_dir = os.path.dirname(os.path.abspath(__file__))

ref_image_paths = [
    os.path.join(script_dir, "images/Image (2).jpeg"),
    os.path.join(script_dir, "images/Image (4).jpeg"),
    os.path.join(script_dir, "images/Image (5).jpeg"),
    os.path.join(script_dir, "images/Image (6).jpeg"),
    os.path.join(script_dir, "images/Image (7).jpeg"),
    os.path.join(script_dir, "images/Image (12).jpeg"),
    os.path.join(script_dir, "images/Image (13).jpeg"),
    os.path.join(script_dir, "images/Image (14).jpeg"),
    os.path.join(script_dir, "images/Image (15).jpeg"),
    os.path.join(script_dir, "images/Image (16).jpeg"),
    os.path.join(script_dir, "images/Image (17).jpeg"),
    os.path.join(script_dir, "images/Image (18).jpeg"),
    os.path.join(script_dir, "images/Image (19).jpeg")
]

ref_mask_paths = [
    os.path.join(script_dir, "cropped", "crop_Image (2).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (4).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (5).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (6).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (7).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (12).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (13).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (14).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (15).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (16).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (17).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (18).jpeg"),
    os.path.join(script_dir, "cropped", "crop_Image (19).jpeg")
]

ref_mask_paths1 = [None] * 8

video_path = os.path.join(script_dir, "MicrosoftTeams-video.mp4")

output_dir = os.path.join(script_dir, "output_results")
if os.path.exists(output_dir):
    shutil.rmtree(output_dir)

os.makedirs(output_dir, exist_ok=True)


save_video = True
display_window = True

def load_images_and_masks(image_paths, mask_paths):
    images = []
    masks = []
    for img_path, mask_path in zip(image_paths, mask_paths):
        img = cv2.imread(img_path)
        if img is None:
            raise FileNotFoundError(f"Nie można wczytać obrazu: {img_path}")
        images.append(img)
        if mask_path and os.path.exists(mask_path):
            mask = cv2.imread(mask_path)
            if mask is not None and mask.ndim == 3:
                mask = cv2.cvtColor(mask, cv2.COLOR_BGR2GRAY)
            mask = cv2.threshold(mask, 127, 255, cv2.THRESH_BINARY)[1]
        else:
            mask = None
        masks.append(mask)
    return images, masks

def create_detector_and_matcher(method="SIFT"):
    method = method.upper()
    if method == "SIFT":
        detector = cv2.SIFT_create()
        matcher = cv2.BFMatcher(cv2.NORM_L2)
        ratio_thresh = 0.75
    elif method == "ORB":
        detector = cv2.ORB_create(nfeatures=500)
        matcher = cv2.BFMatcher(cv2.NORM_HAMMING)
        ratio_thresh = 0.75
    else:
        raise ValueError("Nieznana metoda detekcji cech: {}".format(method))
    return detector, matcher, ratio_thresh

def extract_features(detector, images, masks=None):
    features_list = []
    for idx, img in enumerate(images):
        gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        mask = None
        if masks is not None:
            mask = masks[idx]
            if mask is not None and mask.ndim == 3:
                mask = cv2.cvtColor(mask, cv2.COLOR_BGR2GRAY)
        keypoints, descriptors = detector.detectAndCompute(gray, mask)
        features_list.append({
            "image": img,
            "keypoints": keypoints,
            "descriptors": descriptors
        })
    return features_list

def process_video_frames(detector, matcher, ratio_thresh, ref_features, method_name="SIFT"):
    cap = cv2.VideoCapture(video_path)
    if not cap.isOpened():
        raise FileNotFoundError(f"Nie można otworzyć pliku wideo: {video_path}")
    fps = cap.get(cv2.CAP_PROP_FPS) or 30.0
    frame_width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    frame_height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
    total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT)) or None
    if save_video:
        fourcc = cv2.VideoWriter_fourcc(*"mp4v")
        out_video_path = os.path.join(output_dir, f"result_{method_name}.mp4")
        out_writer = cv2.VideoWriter(out_video_path, fourcc, fps, (frame_width, frame_height))
    else:
        out_writer = None
    total_good_matches = [0] * len(ref_features)
    best_match_count = [0] * len(ref_features)
    frame_idx = 0
    while True:
        ret, frame = cap.read()
        if not ret:
            break
        frame_idx += 1
        gray_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        kp_frame, des_frame = detector.detectAndCompute(gray_frame, None)
        best_ref_index = None
        best_num_matches = 0
        best_matches = None
        for i, ref in enumerate(ref_features):
            ref_kp = ref["keypoints"]
            ref_des = ref["descriptors"]
            if ref_des is None or des_frame is None:
                num_good = 0
            else:
                matches = matcher.knnMatch(ref_des, des_frame, k=2)
                good_matches = []
                for m, n in matches:
                    if m.distance < ratio_thresh * n.distance:
                        good_matches.append(m)
                num_good = len(good_matches)
            total_good_matches[i] += num_good
            if num_good > best_num_matches:
                best_num_matches = num_good
                best_ref_index = i
                best_matches = good_matches
        if best_ref_index is not None and best_matches is not None:
            best_match_count[best_ref_index] += 1
            if best_num_matches >= 4:
                ref_kp = ref_features[best_ref_index]["keypoints"]
                src_pts = np.float32([ref_kp[m.queryIdx].pt for m in best_matches]).reshape(-1, 1, 2)
                dst_pts = np.float32([kp_frame[m.trainIdx].pt for m in best_matches]).reshape(-1, 1, 2)
                M, mask = cv2.findHomography(src_pts, dst_pts, cv2.RANSAC, 5.0)
                if M is not None:
                    h, w = ref_features[best_ref_index]["image"].shape[:2]
                    ref_corners = np.float32([[0, 0], [0, h-1], [w-1, h-1], [w-1, 0]]).reshape(-1, 1, 2)
                    proj_corners = cv2.perspectiveTransform(ref_corners, M)
                    cv2.polylines(frame, [np.int32(proj_corners)], isClosed=True, color=(0, 255, 0), thickness=3, lineType=cv2.LINE_AA)
        out_frame_path = os.path.join(output_dir, f"{method_name}_frame_{frame_idx:04d}.jpg")
        cv2.imwrite(out_frame_path, frame)
        if display_window:
            cv2.imshow(f"Video ({method_name})", frame)
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break
        if out_writer is not None:
            out_writer.write(frame)
    cap.release()
    if out_writer is not None:
        out_writer.release()
    if display_window:
        cv2.destroyAllWindows()
    stats_path = os.path.join(output_dir, f"stats_{method_name}.txt")
    with open(stats_path, 'w', encoding='utf-8') as f:
        f.write(f"Statystyki dopasowań dla metody {method_name}:\n")
        for i, img_path in enumerate(ref_image_paths):
            f.write(f"- Obraz {img_path}: suma dobrych dopasowań = {total_good_matches[i]}, klatek gdzie był najlepszy = {best_match_count[i]}\n")
        best_overall_idx = int(np.argmax(total_good_matches))
        f.write(f"-> Najwięcej dopasowań łącznie uzyskał obraz: {ref_image_paths[best_overall_idx]} ({total_good_matches[best_overall_idx]} dopasowań)\n")
        best_frames_idx = int(np.argmax(best_match_count))
        f.write(f"-> Najczęściej najlepszym dopasowaniem był obraz: {ref_image_paths[best_frames_idx]} (był najlepszy w {best_match_count[best_frames_idx]} klatkach)\n")
    return total_good_matches, best_match_count

ref_images, ref_masks = load_images_and_masks(ref_image_paths, ref_mask_paths)
sift_detector, sift_matcher, sift_ratio = create_detector_and_matcher("SIFT")
sift_ref_features = extract_features(sift_detector, ref_images, ref_masks)
sift_total_matches, sift_best_counts = process_video_frames(sift_detector, sift_matcher, sift_ratio, sift_ref_features, method_name="SIFT")

orb_detector, orb_matcher, orb_ratio = create_detector_and_matcher("ORB")
orb_ref_features = extract_features(orb_detector, ref_images, ref_masks)
orb_total_matches, orb_best_counts = process_video_frames(orb_detector, orb_matcher, orb_ratio, orb_ref_features, method_name="ORB")
