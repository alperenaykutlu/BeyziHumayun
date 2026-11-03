typedef PlayGamesProfile = ({String displayName, bool isDemo});

abstract interface class PlayGamesProfileConnector {
  Future<PlayGamesProfile> connect();
}

/// Temporary local profile while the Play Console game ID is unavailable.
final class DemoPlayGamesProfileConnector implements PlayGamesProfileConnector {
  @override
  Future<PlayGamesProfile> connect() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return (displayName: 'Demo Oyuncu', isDemo: true);
  }
}

// Real Play Games v2 connection will replace DemoPlayGamesProfileConnector
// when the Play Console game ID and Android OAuth configuration are provided.
// Native Android will use PlayGamesSdk.initialize, GamesSignInClient and
// PlayersClient.getCurrentPlayer; no Firebase initialization is needed here.
