
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ApiTestingPage(),
  ));
}

class ApiTestingPage extends StatefulWidget {
  const ApiTestingPage({super.key});

  @override
  State<ApiTestingPage> createState() => _ApiTestingPageState();
}

class _ApiTestingPageState extends State<ApiTestingPage> {
  final FlutterSecureStorage secureStorage =
  const FlutterSecureStorage();

  int selectedStatus = 200;
  bool isLoading = false;
  int? responseCode;
  String message = 'Select a status code and test the API.';

  String tokenMessage = '';
  final TextEditingController tokenController =
  TextEditingController();

  final List<int> statusCodes = [
    200, 201, 400, 401, 404, 500
  ];

  Future<void> testApi() async {
    setState(() {
      isLoading = true;
      responseCode = null;
      message = 'Loading...';
    });

    try {
      final response = await http.get(
        Uri.parse('https://httpbin.org/status/$selectedStatus'),
      );

      setState(() {
        responseCode = response.statusCode;
        isLoading = false;

        if (response.statusCode == 200 ||
            response.statusCode == 201) {
          message = 'API request successful!';
        } else {
          message = 'API returned an error status.';
        }
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        message = 'Network error. Please try again.';
      });
    }
  }

  Future<void> saveToken() async {
    if (tokenController.text.trim().isEmpty) {
      setState(() {
        tokenMessage = 'Please enter a token first.';
      });
      return;
    }

    try {
      await secureStorage.write(
        key: 'auth_token',
        value: tokenController.text.trim(),
      );

      setState(() {
        tokenMessage = 'Token saved securely!';
      });
    } catch (e) {
      setState(() {
        tokenMessage = 'Could not save token: $e';
      });
    }
  }

  Future<void> readToken() async {
    try {
      String? token =
      await secureStorage.read(key: 'auth_token');

      setState(() {
        tokenMessage = token == null
            ? 'No saved token found.'
            : 'Token retrieved successfully: $token';
      });
    } catch (e) {
      setState(() {
        tokenMessage = 'Could not read token: $e';
      });
    }
  }

  Future<void> deleteToken() async {
    try {
      await secureStorage.delete(key: 'auth_token');

      setState(() {
        tokenMessage = 'Token deleted successfully.';
      });
    } catch (e) {
      setState(() {
        tokenMessage = 'Could not delete token: $e';
      });
    }
  }

  @override
  void dispose() {
    tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Testing'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test API Status Codes',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<int>(
              value: selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Select Status Code',
                border: OutlineInputBorder(),
              ),
              items: statusCodes.map((code) {
                return DropdownMenuItem<int>(
                  value: code,
                  child: Text(code.toString()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedStatus = value;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: isLoading ? null : testApi,
              child: const Text('Test API'),
            ),

            const SizedBox(height: 20),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),

            if (!isLoading)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      Text(
                        responseCode == null
                            ? 'API Result'
                            : 'Status Code: $responseCode',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(message),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: isLoading ? null : testApi,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),

            const Divider(height: 40),

            const Text(
              'Secure Token Storage',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: tokenController,
              decoration: const InputDecoration(
                labelText: 'Enter Demo Token',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: saveToken,
              child: const Text('Save Token Securely'),
            ),

            ElevatedButton(
              onPressed: readToken,
              child: const Text('Read Saved Token'),
            ),

            ElevatedButton(
              onPressed: deleteToken,
              child: const Text('Delete Token'),
            ),

            const SizedBox(height: 15),

            Text(
              tokenMessage,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
