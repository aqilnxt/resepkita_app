// ignore_for_file: constant_identifier_names
part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const DETAIL = _Paths.DETAIL;
  static const SAVED = _Paths.SAVED;
  static const SHOPPING = _Paths.SHOPPING;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const DETAIL = '/detail';
  static const SAVED = '/saved';
  static const SHOPPING = '/shopping';
}
