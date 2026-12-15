
final class LanguageSettingViewController: UIBaseViewController {

    override func initProperty() {
        title = String(localized: "语言")
        hidesBottomBarWhenPushed = true
        view.backgroundColor = .colorBg
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func loadData() async -> Result {
        .result
    }

    override func bgView() -> UIView? {
        AppBgView()
    }

    override func resultView() -> UIView {
        let root = UIView()
        root.backgroundColor = .clear
        let scroll = UIScrollView()
        scroll.alwaysBounceVertical = true
        scroll.showsVerticalScrollIndicator = false
        scroll.backgroundColor = .clear
        viewDidAddedBlock = { [weak self, weak root] in
            guard let self, let root else { return }
            Layout.pin(scroll, to: root, guide: .safeArea)
            Layout.pin(
                self.page(),
                to: scroll,
                insets: UIEdgeInsets(top: 12, left: 0, bottom: 28, right: 0)
            )
        }
        return root
    }

    private func page() -> Column {
        let current = AppLanguage.current
        let systemSubtitle = AppLanguage.resolvedSystemLanguage.nativeName

        let systemCard = UIView()
            .color(.colorSurface1)
            .cornerRadius(CornerRadius(AppMetric.radiusCard))
            .child(
                languageRow(
                    language: .system,
                    primaryTitle: AppLanguage.system.nativeName,
                    subtitle: systemSubtitle,
                    isSelected: current == .system
                )
            )
        systemCard.clipsToBounds = true

        let listContainer = UIView()
            .color(.colorSurface1)
            .cornerRadius(CornerRadius(AppMetric.radiusCard))
        listContainer.clipsToBounds = true

        let listColumn = Column(spacing: 0, mainAxisSize: .min, crossAxisAlignment: .stretch) {
            for (index, lang) in AppLanguage.supportedLanguages.enumerated() {
                let localized = lang.localizedDisplayName
                let subtitle = localized == lang.nativeName ? nil : localized
                languageRow(
                    language: lang,
                    primaryTitle: lang.nativeName,
                    subtitle: subtitle,
                    isSelected: current == lang
                )
                if index < AppLanguage.supportedLanguages.count - 1 {
                    separatorLine()
                }
            }
        }
        Layout.pin(listColumn, to: listContainer)

        return Column(spacing: 0, mainAxisSize: .min, crossAxisAlignment: .stretch) {
            UIView()
                .setPadding(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
                .child(systemCard)
            Gap(16)
            UIView()
                .setPadding(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
                .child(listContainer)
        }
    }

    private func languageRow(
        language: AppLanguage,
        primaryTitle: String,
        subtitle: String?,
        isSelected: Bool
    ) -> UIView {
        let titleLabel = UILabel(
            text: primaryTitle,
            maxLines: 1,
            font: .fontListTitle,
            fontColor: isSelected ? .colorAccent : .colorTextPrimary
        )
        let textColumn: Column
        if let subtitle {
            let subLabel = UILabel(
                text: subtitle,
                maxLines: 1,
                font: .fontMeta,
                fontColor: .colorTextSecondary
            )
            textColumn = Column(spacing: 2, crossAxisAlignment: .stretch) {
                titleLabel
                subLabel
            }
        } else {
            textColumn = Column(spacing: 0, crossAxisAlignment: .stretch) {
                titleLabel
            }
        }

        let check = UIImageView(
            image: UIImage(
                systemName: "checkmark",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
            )
        )
        check.tintColor = .colorAccent
        check.isHidden = !isSelected

        let row = Row(spacing: 12, crossAxisAlignment: .center) {
            textColumn
            Spacer()
            check
        }

        let control = UIControl()
        control.backgroundColor = .clear
        control.addAction(UIAction { [weak self] _ in
            self?.didSelect(language)
        }, for: .touchUpInside)
        let vertical: CGFloat = subtitle == nil ? 15 : 11
        let content = Layout.pin(
            row,
            to: control,
            insets: UIEdgeInsets(top: vertical, left: 16, bottom: vertical, right: 16)
        )
        content.isUserInteractionEnabled = false
        return control
    }

    private func separatorLine() -> UIView {
        UIView()
            .setPadding(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0))
            .child(
                UIView()
                    .color(.colorLine)
                    .height(1.0 / UIScreen.main.scale)
            )
    }

    private func didSelect(_ language: AppLanguage) {
        if language == AppLanguage.current {
            navigationController?.popViewController(animated: true)
            return
        }
        AppLanguage.select(language)
    }
}
