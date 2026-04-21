import cv2
import os

script_dir = os.path.dirname(os.path.abspath(__file__))

ref_image_paths = [
    os.path.join(script_dir, "../data/images/Image (2).jpeg"),
    os.path.join(script_dir, "../data/images/Image (4).jpeg"),
    os.path.join(script_dir, "../data/images/Image (5).jpeg"),
    os.path.join(script_dir, "../data/images/Image (6).jpeg"),
    os.path.join(script_dir, "../data/images/Image (7).jpeg"),
    os.path.join(script_dir, "../data/images/Image (12).jpeg"),
    os.path.join(script_dir, "../data/images/Image (13).jpeg"),
    os.path.join(script_dir, "../data/images/Image (14).jpeg"),
    os.path.join(script_dir, "../data/images/Image (15).jpeg"),
    os.path.join(script_dir, "../data/images/Image (16).jpeg"),
    os.path.join(script_dir, "../data/images/Image (17).jpeg"),
    os.path.join(script_dir, "../data/images/Image (18).jpeg"),
    os.path.join(script_dir, "../data/images/Image (19).jpeg")
]


def crop_and_save_all_images():
    crop_dir = os.path.join(script_dir, "../output/cropped")
    os.makedirs(crop_dir, exist_ok=True)

    for img_path in ref_image_paths:
        img = cv2.imread(img_path)
        if img is None:
            print(f"Cannot load: {img_path}")
            continue

        clone = img.copy()
        current_filename = os.path.basename(img_path)
        cv2.namedWindow("image")

        cv2.createTrackbar("low", "image", 0, img.shape[0], lambda x: None)
        cv2.createTrackbar("high", "image", 0, img.shape[1], lambda x: None)
        cv2.createTrackbar("ksize", "image", 100, img.shape[1], lambda x: None)

        while True:
            low = cv2.getTrackbarPos("low", "image")
            high = cv2.getTrackbarPos("high", "image")
            ksize = cv2.getTrackbarPos("ksize", "image")

            if ksize < 10:
                ksize = 10

            cropped = clone[low:low + int(ksize / 2), high:high + ksize]

            cv2.imshow("image", cropped)

            key = cv2.waitKey(1) & 0xFF
            if key == ord("s"):
                save_path = os.path.join(crop_dir, f"crop_{current_filename}")
                cv2.imwrite(save_path, cropped)
                print(f"[SAVED] {save_path}")
                break
            elif key == ord("n"):
                print(f"[SKIPPED] {current_filename}")
                break
            elif key == ord("q"):
                print("[END]")
                cv2.destroyAllWindows()
                return

        cv2.destroyAllWindows()


crop_and_save_all_images()
