import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sampatti_bazar/core/utils/user_role.dart';
import 'package:sampatti_bazar/features/auth/domain/user_model.dart';

class RoutingUtils {
  static const String providerPendingRoute = '/provider-pending';

  /// Map a user role to its corresponding application route.
  ///
  /// Provider roles land on [providerPendingRoute] until an admin approves
  /// them.
  static String getRouteByRole(String? role, {required bool providerApproved}) {
    if (UserRole.isProvider(role) && !providerApproved) {
      return providerPendingRoute;
    }
    switch (UserRole.normalize(role)) {
      case UserRole.builderAgent:
        return '/provider/builder';
      case UserRole.constructionPartner:
        return '/provider/construction';
      case UserRole.legalAdvisor:
        return '/provider/legal';
      case UserRole.materialVendor:
        return '/provider/marketplace';
      case UserRole.loanExpert:
        return '/provider/finance';
      case UserRole.packersMovers:
        return '/provider/movers';
      default:
        return '/home';
    }
  }

  /// Perform navigation based on the user's role.
  static void navigateByRole(BuildContext context, UserModel user) {
    context.go(getRouteByRole(user.role, providerApproved: user.providerApproved));
  }
}
