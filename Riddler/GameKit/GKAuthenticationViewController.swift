import Foundation
import GameKit
import OSLog
import SwiftUI

class GKAuthenticationViewController: UIViewController {

	// MARK: Lifecycle

	init(failed: @escaping (Error) -> Void, authenticated: @escaping (GKLocalPlayer) -> Void) {
		self.failed = failed
		self.authenticated = authenticated
		super.init(nibName: nil, bundle: nil)
	}

	@available(*, unavailable)
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		guard !hasStartedAuthentication else { return }
		hasStartedAuthentication = true

		GKAuthentication.shared.authenticate { [weak self] authenticationViewController in
			self?.add(authenticationViewController)
		} failed: { [weak self] error in
			Logger.gameCenter.error("Authentication failed with error: \(error.localizedDescription)")
			self?.failed(error)
		} authenticated: { [weak self] player in
			Logger.gameCenter.info("Played authenticated \(player.displayName)")
			self?.authenticated(player)
		}
	}

	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		removeAll()
	}

	// MARK: Internal

	let failed: (Error) -> Void
	let authenticated: (GKLocalPlayer) -> Void

	private var hasStartedAuthentication = false

}
