import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/components/my_snackbar.dart';
import 'package:chatting/core/cubit/user_cubit.dart';
import 'package:chatting/core/services/fire_store_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class EditNamePage extends StatefulWidget {
  final String name;
  const EditNamePage({super.key, required this.name});

  @override
  State<EditNamePage> createState() => _EditNamePageState();
}

class _EditNamePageState extends State<EditNamePage> {
  @override
  void initState() {
    _controller.text = widget.name;
    super.initState();
  }

  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: Text('Edit Name')),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Form(
                    key: _key,
                    child: CustomizedField(
                      maxLength: 15,
                      hint: 'Enter a new name..',
                      controller: _controller,
                      textInputType: TextInputType.text,
                    ),
                  ),
                  Gap(15),
                  CustomizedBtn(
                    color: const Color(0xff3E9341),
                    onPressed: () async {
                      if (_key.currentState!.validate()) {
                        setState(() {
                          isLoading = true;
                        });
                        await FireStoreServices().updateName(_controller.text);

                        if (!mounted) return;

                        MySnackBar.show(
                          context,
                          'Your name updated to ${_controller.text}',
                        );
                        context.read<UserCubit>().fetchUserData(); // safe here
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'home',
                          (_) => false,
                        );
                        setState(() {
                          isLoading = false;
                        });
                      }
                    },
                    title: Text(
                      'Update',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        isLoading ? CustomizedLoading() : SizedBox.shrink(),
      ],
    );
  }
}
