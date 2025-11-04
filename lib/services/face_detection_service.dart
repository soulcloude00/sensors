import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:camera/camera.dart';
import 'dart:ui' as ui;

class FaceDetectionService {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  Future<bool> detectFace(CameraImage image) async {
    final InputImage inputImage = InputImage.fromBytes(
      bytes: image.planes[0].bytes,
      metadata: InputImageMetadata(
        size: ui.Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.bgra8888,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );

    final List<Face> faces = await _faceDetector.processImage(inputImage);
    return faces.isNotEmpty;
  }

  Future<bool> detectFaceFromFile(String imagePath) async {
    final InputImage inputImage = InputImage.fromFilePath(imagePath);
    final List<Face> faces = await _faceDetector.processImage(inputImage);
    return faces.isNotEmpty;
  }

  Future<List<double>?> extractFaceEmbedding(String imagePath) async {
    final InputImage inputImage = InputImage.fromFilePath(imagePath);
    final List<Face> faces = await _faceDetector.processImage(inputImage);

    if (faces.isEmpty) return null;

    // For simplicity, we'll use basic facial landmarks as a simple "embedding"
    // In a real app, you'd use a proper face recognition model
    final face = faces.first;
    final embedding = <double>[];

    // Add bounding box coordinates
    embedding.add(face.boundingBox.left);
    embedding.add(face.boundingBox.top);
    embedding.add(face.boundingBox.right);
    embedding.add(face.boundingBox.bottom);

    // Add landmark positions if available
    if (face.landmarks[FaceLandmarkType.leftEye] != null) {
      embedding.add(face.landmarks[FaceLandmarkType.leftEye]!.position.x.toDouble());
      embedding.add(face.landmarks[FaceLandmarkType.leftEye]!.position.y.toDouble());
    }

    if (face.landmarks[FaceLandmarkType.rightEye] != null) {
      embedding.add(face.landmarks[FaceLandmarkType.rightEye]!.position.x.toDouble());
      embedding.add(face.landmarks[FaceLandmarkType.rightEye]!.position.y.toDouble());
    }

    if (face.landmarks[FaceLandmarkType.noseBase] != null) {
      embedding.add(face.landmarks[FaceLandmarkType.noseBase]!.position.x.toDouble());
      embedding.add(face.landmarks[FaceLandmarkType.noseBase]!.position.y.toDouble());
    }

    if (face.landmarks[FaceLandmarkType.leftMouth] != null) {
      embedding.add(face.landmarks[FaceLandmarkType.leftMouth]!.position.x.toDouble());
      embedding.add(face.landmarks[FaceLandmarkType.leftMouth]!.position.y.toDouble());
    }

    if (face.landmarks[FaceLandmarkType.rightMouth] != null) {
      embedding.add(face.landmarks[FaceLandmarkType.rightMouth]!.position.x.toDouble());
      embedding.add(face.landmarks[FaceLandmarkType.rightMouth]!.position.y.toDouble());
    }

    return embedding;
  }

  void dispose() {
    _faceDetector.close();
  }
}
