import cv2
import numpy as np
import os
import shutil

script_dir = os.path.dirname(os.path.abspath(__file__))

ref_key_image_paths = []

video_path = os.path.join(script_dir, "../data/video/MicrosoftTeams-video.mp4")

output_dir = os.path.join(script_dir, "../output/results")
if os.path.exists(output_dir):
    shutil.rmtree(output_dir)
os.makedirs(output_dir, exist_ok=True)

save_video = True
display_window = True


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
        raise ValueError("Unknown feature detection method: {}".format(method))
    return detector, matcher, ratio_thresh


def extract_features(detector, images):
    features_list = []
    for img in images:
        gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        keypoints, descriptors = detector.detectAndCompute(gray, None)
        features_list.append({
            "image": img,
            "keypoints": keypoints,
            "descriptors": descriptors
        })
    return features_list


def process_video_frames(detector, matcher, ratio_thresh, ref_features, method_name="SIFT"):
    cap = cv2.VideoCapture(video_path)
    if not cap.isOpened():
        raise FileNotFoundError(f"Cannot open video file: {video_path}")
    fps = cap.get(cv2.CAP_PROP_FPS) or 30.0
    frame_width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    frame_height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))

    if save_video:
        fourcc = cv2.VideoWriter_fourcc(*"mp4v")
        out_writer = cv2.VideoWriter(
            os.path.join(output_dir, f"result_{method_name}.mp4"),
            fourcc, fps, (frame_width, frame_height)
        )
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
                continue
            matches = matcher.knnMatch(ref_des, des_frame, k=2)
            good_matches = [m for m, n in matches if m.distance < ratio_thresh * n.distance]
            num_good = len(good_matches)

            total_good_matches[i] += num_good
            if num_good > best_num_matches:
                best_num_matches = num_good
                best_ref_index = i
                best_matches = good_matches

        if best_ref_index is not None and best_matches is not None and best_num_matches >= 4:
            best_match_count[best_ref_index] += 1
            ref_kp = ref_features[best_ref_index]["keypoints"]
            src_pts = np.float32([ref_kp[m.queryIdx].pt for m in best_matches]).reshape(-1, 1, 2)
            dst_pts = np.float32([kp_frame[m.trainIdx].pt for m in best_matches]).reshape(-1, 1, 2)
            M, _ = cv2.findHomography(src_pts, dst_pts, cv2.RANSAC, 5.0)
            if M is not None:
                h, w = ref_features[best_ref_index]["image"].shape[:2]
                ref_corners = np.float32([[0, 0], [0, h - 1], [w - 1, h - 1], [w - 1, 0]]).reshape(-1, 1, 2)
                proj_corners = cv2.perspectiveTransform(ref_corners, M)
                cv2.polylines(frame, [np.int32(proj_corners)], isClosed=True, color=(0, 255, 0), thickness=3,
                              lineType=cv2.LINE_AA)

        cv2.imwrite(os.path.join(output_dir, f"{method_name}_frame_{frame_idx:04d}.jpg"), frame)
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
        f.write(f"Match statistics for method {method_name}:\n")
        for i, path in enumerate(ref_key_image_paths):
            f.write(f"- Image {path}: total matches = {total_good_matches[i]}, best in {best_match_count[i]} frames\n")
        if ref_key_image_paths:
            best_total = np.argmax(total_good_matches)
            best_freq = np.argmax(best_match_count)
            f.write(f"\n-> Most matches: {ref_key_image_paths[best_total]} ({total_good_matches[best_total]})\n")
            f.write(f"-> Most frequently best: {ref_key_image_paths[best_freq]} ({best_match_count[best_freq]} times)\n")

    return total_good_matches, best_match_count


ref_images = [cv2.imread(p) for p in ref_key_image_paths]

sift_detector, sift_matcher, sift_ratio = create_detector_and_matcher("SIFT")
sift_ref_features = extract_features(sift_detector, ref_images)
sift_total_matches, sift_best_counts = process_video_frames(
    sift_detector, sift_matcher, sift_ratio, sift_ref_features, method_name="SIFT")

orb_detector, orb_matcher, orb_ratio = create_detector_and_matcher("ORB")
orb_ref_features = extract_features(orb_detector, ref_images)
orb_total_matches, orb_best_counts = process_video_frames(
    orb_detector, orb_matcher, orb_ratio, orb_ref_features, method_name="ORB")
