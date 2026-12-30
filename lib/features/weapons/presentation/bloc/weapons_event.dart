abstract class WeaponsEvent {
  const WeaponsEvent();
}

class FetchWeaponsEvent extends WeaponsEvent {
  const FetchWeaponsEvent();
}

class ToggleWeaponFavoriteEvent extends WeaponsEvent {
  final String weaponId;
  final bool isFavorite;
  const ToggleWeaponFavoriteEvent(this.weaponId, this.isFavorite);
}

class AuthUserChangedEvent extends WeaponsEvent {
  final String? userId;

  const AuthUserChangedEvent(this.userId);
}
