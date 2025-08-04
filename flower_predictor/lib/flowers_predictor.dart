import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class FlowerPredictor extends StatefulWidget {
  @override
  _FlowerPredictorState createState() => _FlowerPredictorState();
}

class _FlowerPredictorState extends State<FlowerPredictor> {
  File? _image;
  String _result = '';
  bool _loading = false;
  final picker = ImagePicker();

  // Your server IP address
  final String _serverIp = 'http://192.168.1.80:5000/predict';

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = 'Uploading image...';
      });
      await _uploadAndPredict(_image!);
    }
  }

  Future<void> _uploadAndPredict(File imageFile) async {
    setState(() {
      _loading = true;
    });

    var request = http.MultipartRequest('POST', Uri.parse(_serverIp));

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);

        String source = json['source'] ?? 'Unknown';
        String className = json['class'] ?? 'Unknown';
        String confidence = '';

        if (source == 'TensorFlow') {
          double confidenceValue = double.parse(json['confidence']);
          confidence = '%${(confidenceValue * 100).toStringAsFixed(2)}';
        } else if (source == 'Gemini') {
          confidence = json['confidence'] ?? 'Unknown';
        } else {
          confidence = 'Unknown';
        }

        setState(() {
          _result = 'Prediction: $className ($confidence) - Source: $source';
        });
      } else {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);
        setState(() {
          _result = 'Prediction failed: ${json['error'] ?? 'Unknown error'}';
        });
      }
    } on SocketException {
      setState(() {
        _result =
            'Connection error: Unable to reach server. Check the IP address.';
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Flower Prediction')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _image == null
                  ? Text('Please select an image.')
                  : Image.file(_image!, height: 250),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _pickImage,
                child: Text('Select Image'),
              ),
              SizedBox(height: 20),
              _loading
                  ? CircularProgressIndicator()
                  : Text(
                      _result,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
