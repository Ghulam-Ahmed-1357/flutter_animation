import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';

class ProfileApiPractice extends StatefulWidget {
  const ProfileApiPractice({super.key});

  @override
  State<ProfileApiPractice> createState() => _ProfileApiPracticeState();
}

class _ProfileApiPracticeState extends State<ProfileApiPractice> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  List<ProfileModel> profileList = [];
  bool isLoading = false;
  bool isSending = false;
  File? selectedImage;
  final baseUrl = 'http://192.168.10.174:8000/api';
  final dio = Dio();

  Future<void> pickImage() async {
    // final pickedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
    // if (pickedImage != null) {
    //   setState(() {
    //     selectedImage = File(pickedImage.path);
    //   });
    // }
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
    });
    try {
      var resp = await dio.get(
        '$baseUrl/profile',
        options: Options(headers: {"Accept": "application/json"}),
      );
      if (resp.data != null && resp.statusCode == 200) {
        setState(() {
          profileList = ProfileModel.fromJsonToList(resp.data);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data fetched successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Error $e');
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> sendData(Map<String, dynamic> data) async {
    setState(() {
      isSending = true;
    });
    try {
      var resp = await Dio().post(
        '$baseUrl/profile',
        options: Options(headers: {"Accept": "application/json"}),
        data: FormData.fromMap(data),
      );
      if (resp.data != null && resp.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
        await fetchData();
        nameController.clear();
        emailController.clear();
        selectedImage = null;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.statusMessage ?? 'Error saving data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error $e');
    }

    setState(() {
      isSending = false;
    });
  }

  Future<void> updateData(Map<String, dynamic> data, int id) async {
    setState(() {
      isSending = true;
    });
    try {
      var resp = await Dio().post(
        '$baseUrl/profile/$id',
        options: Options(headers: {"Accept": "application/json"}),
        data: FormData.fromMap(data),
      );
      if (resp.data != null && resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        await fetchData();
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.statusMessage ?? 'Error saving data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error $e');
    }

    setState(() {
      isSending = false;
    });
  }

  @override
  initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text('Profile')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await fetchData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: TextField(
                            controller: emailController,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: TextField(
                            readOnly: true,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: selectedImage?.path ?? 'Select image',
                            ),
                            onTap: pickImage,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          sendData({
                            "name": nameController.text,
                            "email": emailController.text,
                            "image": selectedImage != null
                                ? await MultipartFile.fromFile(
                                    selectedImage!.path,
                                    filename: selectedImage!.path
                                        .split('/')
                                        .last,
                                  )
                                : null,
                          });
                        },
                        child: isSending
                            ? const CircularProgressIndicator()
                            : Text('Upload Profile'),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.separated(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            final item = profileList[index];
                            return ListTile(
                              leading: ClipOval(
                                child: item.image != null && item.image != ''
                                    ? CachedNetworkImage(
                                        imageUrl: item.image ?? '',
                                        fit: BoxFit.cover,
                                        width: 50,
                                        height: 50,
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.person),
                                      )
                                    : Container(
                                        height: 50,
                                        width: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                        ),
                                        child: Icon(Icons.person),
                                      ),
                              ),
                              title: Text(item.name),
                              subtitle: Text(item.email),
                              trailing: Column(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      nameController.text = item.name;
                                      emailController.text = item.email;
                                      if (item.image != null) {
                                        selectedImage = File(item.image!);
                                      }
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: Text('Edit Profile'),
                                            content: SingleChildScrollView(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade300,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12.0,
                                                          ),
                                                      child: TextField(
                                                        controller:
                                                            nameController,
                                                        decoration:
                                                            InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade300,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12.0,
                                                          ),
                                                      child: TextField(
                                                        controller:
                                                            emailController,
                                                        decoration:
                                                            InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.grey.shade300,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 12.0,
                                                          ),
                                                      child: TextField(
                                                        readOnly: true,
                                                        decoration:
                                                            InputDecoration(
                                                              border:
                                                                  InputBorder
                                                                      .none,
                                                              hintText:
                                                                  selectedImage
                                                                      ?.path ??
                                                                  'Select image',
                                                            ),
                                                        onTap: pickImage,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Text('Cancel'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () async {
                                                  updateData({
                                                    "name": nameController.text,
                                                    "email":
                                                        emailController.text,
                                                    "image":
                                                        selectedImage != null &&
                                                            selectedImage
                                                                    ?.path !=
                                                                ''
                                                        ? await MultipartFile.fromFile(
                                                            selectedImage!.path,
                                                            filename:
                                                                selectedImage!
                                                                    .path
                                                                    .split('/')
                                                                    .last,
                                                          )
                                                        : null,
                                                    '_method': 'PUT',
                                                  }, item.id);
                                                },
                                                child: isSending
                                                    ? CircularProgressIndicator()
                                                    : Text('Update'),
                                              ),
                                            ],
                                          );
                                        },
                                      ).then((_) {
                                        nameController.clear();
                                        emailController.clear();
                                        selectedImage = null;
                                      });
                                    },
                                    child: Icon(Icons.edit),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () async {
                                      var resp = await dio.delete(
                                        '$baseUrl/profile/${item.id}',
                                        options: Options(
                                          headers: {
                                            "Accept": "application/json",
                                          },
                                        ),
                                      );
                                      if (resp.data != null &&
                                          resp.statusCode == 200) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Profile deleted successfully',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                        await fetchData();
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Error deleting profile',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                    child: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 15),
                          itemCount: profileList.length,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class ProfileModel {
  int id;
  String name;
  String email;
  String? image;
  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.image,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'image': image ?? ''};
  }

  static List<ProfileModel> fromJsonToList(List json) {
    return json.map((data) {
      return ProfileModel.fromJson(data);
    }).toList();
  }
}
