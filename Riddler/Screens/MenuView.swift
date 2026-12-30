import GameKit
import SwiftUI

// MARK: - MenuView

struct MenuView: View {

	// MARK: Internal

	@StateObject var startupManager: StartupManager
	@StateObject var game: GameplayManager

	var body: some View {
		NavigationStack(path: $game.navigationPath) {
			ZStack {
				VStack {
					Spacer()
					Spacer()
					Text("Riddler")
						.kerning(-2)
						.font(RKFonts.Abel.regular.swiftUIFont(fixedSize: 110))
						.foregroundStyle(RKColors.accent.swiftUIColor)

					Spacer()

					ZStack {
						Grid {
							GridRow {
								Button(action: startTapped) {
									Text("Start")
										.font(RKFonts.Teko.regular.swiftUIFont(fixedSize: 48))
										.frame(width: 216, height: 64)
										.padding(.bottom, -2)
										.padding(.top, 2)
								}
								.buttonStyle(RKButtonStyle(style: .accent))
								.gridCellColumns(3)
							}

							GridRow {
								RKIconButton(icon: Image(systemName: "trophy"), size: .large, action: achievementsTapped)
								RKIconButton(icon: Image(systemName: "person.and.background.striped.horizontal"), size: .large, action: leaderboardTapped)
								RKIconButton(icon: Image(systemName: "gearshape"), size: .large, action: settingsTapped)
							}
						}
						.opacity(isMenuReady ? 1 : 0)
						.allowsHitTesting(isMenuReady)
						.accessibilityHidden(!isMenuReady)

						ProgressView()
							.controlSize(.large)
							.tint(RKColors.accent.swiftUIColor)
							.opacity(isMenuReady ? 0 : 1)
					}

					Spacer()
					Spacer()
				}

				switch startupManager.startupStep {
				case .gameCenter:
					GKAuthenticationView(failed: handleGKError, authenticated: handleGKAuthentication)
				case .adsConsent:
					UMPConsentView(failure: handleUMPError, completion: handleUMPConsent)
				case .complete:
					if gameCenterSheetAfterAuth != nil {
						GKAuthenticationView(failed: handleGKError, authenticated: handleGKAuthentication)
					}
				}
			}
			.ignoresSafeArea(.all)
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.background(RKBackground(isDark: true))
			.navigationDestination(for: NavigationRoute.self) { route in
				switch route {
				case .riddle:
					RiddleView()
				case .hint:
					HintView()
				case .victory:
					VictoryView()
				case .settings:
					SettingsView()
				}
			}
			.sheet(item: $gameCenterSheet) { sheet in
				switch sheet {
				case .achievements: GKAchievementsView()
				case .leaderboard: GKLeaderboardView()
				}
			}
			.alert("Unable to login to Game Center", isPresented: $showGKError) {
				Button("OK", role: .cancel) {}
			}
			.analyticsScreen(.menu())
		}
		.environmentObject(game)
	}

	// MARK: Private

	private enum GameCenterSheet: Identifiable {
		case achievements
		case leaderboard

		var id: Self { self }
	}

	@State private var gameCenterSheet: GameCenterSheet?
	@State private var gameCenterSheetAfterAuth: GameCenterSheet?
	@State private var showGKError = false

	private var isMenuReady: Bool {
		startupManager.startupStep == .complete && gameCenterSheetAfterAuth == nil
	}

	private func startTapped() {
		Analytics.shared.event(.tapStart())
		game.startTapped()
	}

	private func settingsTapped() {
		Analytics.shared.event(.tapSettings())
		game.navigationPath.append(NavigationRoute.settings)
	}

	private func leaderboardTapped() {
		Analytics.shared.event(.tapLeaderboard())
		openGameCenter(.leaderboard)
	}

	private func achievementsTapped() {
		Analytics.shared.event(.tapAchievements())
		openGameCenter(.achievements)
	}

	private func openGameCenter(_ sheet: GameCenterSheet) {
		if GKManager.shared.isAuthenticated {
			gameCenterSheet = sheet
		} else {
			gameCenterSheetAfterAuth = sheet
		}
	}

	private func handleGKAuthentication(player _: GKPlayer) {
		guard startupManager.startupStep == .gameCenter || gameCenterSheetAfterAuth != nil else { return }
		game.handleGameCenterAuthenticated()
		if startupManager.startupStep == .gameCenter {
			startupManager.handleGameCenterComplete()
		} else {
			gameCenterSheet = gameCenterSheetAfterAuth
			gameCenterSheetAfterAuth = nil
		}
	}

	private func handleGKError(error _: Error) {
		guard startupManager.startupStep == .gameCenter || gameCenterSheetAfterAuth != nil else { return }
		showGKError = true
		gameCenterSheetAfterAuth = nil
		if startupManager.startupStep == .gameCenter {
			startupManager.handleGameCenterComplete()
		}
	}

	private func handleUMPConsent() {
		startupManager.handleAdsConsentcomplete()
	}

	private func handleUMPError(error: Error) {
		startupManager.handleAdsConsentcomplete()
	}

}

// MARK: - MenuView_Previews

struct MenuView_Previews: PreviewProvider {
	static var previews: some View {
		MenuView(startupManager: StartupManager(startupStep: .complete), game: GameplayManager(storageManager: PreviewStorageManager()))
	}
}
