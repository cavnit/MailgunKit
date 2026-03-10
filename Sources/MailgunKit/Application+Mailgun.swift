import Vapor

extension Application {
    public struct Mailgun {
        let application: Application

        struct ConfigurationKey: StorageKey {
            typealias Value = MailgunConfiguration
        }

        public var configuration: MailgunConfiguration {
            get {
                guard let config: MailgunConfiguration = self.application.storage[ConfigurationKey.self] else {
                    fatalError("MailgunKit not configured. Use app.mailgun.configuration = ...")
                }
                return config
            }
            nonmutating set {
                self.application.storage[ConfigurationKey.self] = newValue
            }
        }

        public var client: MailgunClient {
            .init(
                client: application.client,
                logger: application.logger,
                configuration: configuration
            )
        }
    }

    public var mailgun: Mailgun {
        .init(application: self)
    }
}
