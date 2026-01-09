import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:http/http.dart' as http;

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final TextEditingController inputController = TextEditingController();
  String userInput = "";

  void getResponse() async {
    String apiKey = "AIzaSyCyLFFMnUxcU7Iz0DYm2NT9a5DpIcVhI1k";
    String url =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey";

    Map<String, dynamic> bodyParams = {
      "contents": [
        {
          "parts": [
            {"text": inputController.text},
          ],
        },
      ],
    };

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bodyParams),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        userInput =
            data['candidates'][0]['content']['parts'][0]['text'] ??
            "No response.";
      });
    } else {
      print("Error: ${response.statusCode}");
      setState(() {
        userInput = "Error from API: ${response.statusCode}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home Page'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(11),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: inputController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(21),
                  ),
                  labelText: 'Enter something',
                  hintText: "Type here",
                ),
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (inputController.text.isNotEmpty) {
                      getResponse();
                    }
                  },
                  child: const Text("Submit"),
                ),
              ),
              const SizedBox(height: 20),
              if (userInput.isNotEmpty)
                GptMarkdown(userInput, style: TextStyle(fontSize: 18)),
            ],
          ),
        ),
      ),
    );
  }
}
