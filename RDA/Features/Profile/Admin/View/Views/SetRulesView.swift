import SwiftUI
struct SetRulesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var vm: GenerationViewModel
    @StateObject private var policyViewModel = PolicyViewModel()
    
    var ruleFor: String?
    var genId: String?
    @State private var showRuleEditor: Bool = false
    @State private var selectedRuleType: (title: String, fieldTitle: String, icon: String, placeholder: String) = ("Set Overtime Rule", "Overtime rule", "overtime", "Add your overtime rule")
    
    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea(.all)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Combined Rules Section
                    if let ruleFor = ruleFor {
                        combinedRulesSection(role: ruleFor)
                    }
                }
                .padding(.bottom, 100) // Add bottom padding for fixed button
            }
            .refreshable {
                if let ruleFor = ruleFor {
                    await policyViewModel.getAllRule(role: ruleFor)
                }
            }
            
            // Fixed Add New Rule Button at Bottom
            VStack {
                Spacer()
                addNewRuleButton
                    .padding(.horizontal)
                    .padding(.bottom, 20)
            }
        }
        .navigationTitle(Text(languageManager.localizedString(forKey: "Set Rules")))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showRuleEditor) {
            RuleEditorScreen(
                title: selectedRuleType.title,
                fieldTitle: selectedRuleType.fieldTitle,
                icon: selectedRuleType.icon,
                placeholder: selectedRuleType.placeholder,
                genId: genId,
                ruleFor: ruleFor
            )
            .environmentObject(languageManager)
        }
        .task {
            if let ruleFor = ruleFor {
                await policyViewModel.getAllRule(role: ruleFor)
            }
        }
    }
    
    private var addNewRuleButton: some View {
        Button(action: {
            // Navigate directly to rule editor (default to Overtime Rule)
            selectedRuleType = ("Set Overtime Rule", "Overtime rule", "overtime", "Add your overtime rule")
            showRuleEditor = true
        }) {
            
            HStack {
                Spacer()
                HStack{
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text(languageManager.localizedString(forKey: "Add New Rule"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                }
                Spacer()
            }
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
    
    private func combinedRulesSection(role: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageManager.localizedString(forKey: "Create New Rule"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                .padding(.horizontal)
            
            if policyViewModel.isLoading && policyViewModel.ruleItems.isEmpty {
                VStack(spacing: 0) {
                    ForEach(0...3, id: \.self) { index in
                        SkeletonPolicyView()
                            .padding()
                        if index < 3 {
                            Divider()
                                .frame(height: 0.6)
                                .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))
                        }
                    }
                }
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                }
                .background(colorScheme == .dark ? Color.clear : Color.white)
                .cornerRadius(16)
                .padding(.horizontal)
            } else {
                VStack(spacing: 0) {
                    // Existing Rules from API
                    if !policyViewModel.ruleItems.isEmpty {
                        ForEach(Array(policyViewModel.ruleItems.enumerated()), id: \.element.ruleID) { index, rule in
                            if let ruleInfo = rule.ruleInfo {
                                let ruleTitle = ruleInfo.policyTitle ?? rule.ruleType ?? ""
                                let ruleSubtitle = ruleInfo.policyDescription ?? ""
                                let generationInfo = rule.generationName ?? ""
                                
                                NavigationLink(destination: RuleEditorScreen(
                                    title: rule.ruleType ?? "",
                                    fieldTitle: ruleInfo.policyTitle ?? "",
                                    icon: ruleInfo.icon,
                                    placeholder: ruleInfo.policyDescription ?? "",
                                    genId: genId,
                                    ruleFor: ruleFor,
                                    existingRule: rule,
                                    onRuleDeleted: {
                                        // Refresh rules list after deletion
                                        Task {
                                            await policyViewModel.getAllRule(role: role)
                                        }
                                    }
                                )) {
                                    RulesRow(
                                        title: ruleTitle,
                                        subtitle: ruleSubtitle.isEmpty ? generationInfo : ruleSubtitle
                                    )
                                }
                                .onAppear {
                                    Task {
                                        await policyViewModel.loadMoreIfNeeded(role: role, currentItem: rule)
                                    }
                                }
                                
                                // Add divider after each existing rule
                                Divider()
                                    .frame(height: 0.6)
                                    .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))
                            }
                        }
                        .animation(.easeInOut(duration: 0.3), value: policyViewModel.ruleItems.count)
                    }
                    
                    // Create New Rule Options
                    NavigationLink(destination: RuleEditorScreen(
                        title: "Set Overtime Rule",
                        fieldTitle: "Overtime rule",
                        icon: "overtime",
                        placeholder: "Add your overtime rule",
                        genId: genId,
                        ruleFor: ruleFor
                    )) {
                        RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit overtime rule")
                    }
                    Divider()
                        .frame(height: 0.6)
                        .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))

                    NavigationLink(destination: RuleEditorScreen(
                        title: "Set Attendance Rule",
                        fieldTitle: "Attendance rule",
                        icon: "attendance_warning",
                        placeholder: "Add your attendance rule",
                        genId: genId,
                        ruleFor: ruleFor
                    )) {
                        RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
                    }
                    Divider()
                        .frame(height: 0.6)
                        .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))

                    NavigationLink(destination: RuleEditorScreen(
                        title: "Set Permission Rule",
                        fieldTitle: "Permission rule",
                        icon: "leave",
                        placeholder: "Add your permission rule",
                        genId: genId,
                        ruleFor: ruleFor
                    )) {
                        RulesRow(title: "Set Permission Rule", subtitle: "Set and edit permission rule")
                    }
                    Divider()
                        .frame(height: 0.6)
                        .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))
                    
                    NavigationLink(destination: RuleEditorScreen(
                        title: "Set Checkin/Checkout Rule",
                        fieldTitle: "Set Checkin/Checkout Rule",
                        icon: "check_in_out",
                        placeholder: "Add your checkin/checkout rule",
                        genId: genId,
                        ruleFor: ruleFor
                    )) {
                        RulesRow(title: "Set checkin/checkout Rule", subtitle: "Set and edit checkin/checkout rule")
                    }
                    
                    // Loading indicator for pagination
                    if policyViewModel.isLoading {
                        Divider()
                            .frame(height: 0.6)
                            .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))
                        ForEach(0...1, id: \.self) { index in
                            SkeletonPolicyView()
                                .padding()
                        }
                    }
                }
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                }
                .background(colorScheme == .dark ? Color.clear : Color.white)
                .cornerRadius(16)
                .padding(.horizontal)
            }
            
            // Error message
            if let error = policyViewModel.errorMessage {
                ErrorMessage(message: error)
                    .padding(.horizontal)
            }
        }
    }
}

struct RulesRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    let title: String
    let subtitle: String
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundColor(colorScheme == .light ? Color.black : Color.white)
                Text(languageManager.localizedString(forKey: subtitle))
                    .foregroundStyle(colorScheme == .light ? Color.gray : Color.white)
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.gray)
        }
        .padding()
    }
}

struct RuleEditorScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @Environment(\.dismiss) var dismiss
    @StateObject var vm = GenerationViewModel()
    
    let title: String
    let fieldTitle: String
    let icon: String?
    let placeholder: String
    var genId: String?
    var ruleFor: String?
    var existingRule: RuleModelItem? = nil
    var onRuleDeleted: (() -> Void)? = nil
    
    @State private var isShowPopup: Bool = false
    
    var body: some View {
        ZStack {
            backgroundColor
            
            ScrollView {
                VStack(spacing: 16) {
                    policyTitleSection
                    policyDescriptionSection
                    policyRulesSection
                    saveButton
                }
                .padding()
            }
            .navigationTitle(Text(languageManager.localizedString(forKey: title)))
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $isShowPopup) {
            AddPolicyItemSheet(viewModel: vm)
        }
        .onAppear {
            // Load existing rule data if provided
            if let existingRule = existingRule {
                vm.loadExistingRuleData(rule: existingRule)
            } else {
                // Reset form for new rule creation
                vm.resetForm()
            }
        }
        .onDisappear {
            // Reset form when leaving the screen
            vm.resetForm()
        }
    }
    
    // MARK: - Subviews
    
    private var backgroundColor: some View {
        Color.background.ignoresSafeArea(.all)
    }
    
    private var policyTitleSection: some View {
        VStack(alignment: .leading) {
            Text(languageManager.localizedString(forKey: "policy_title"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            TextFieldBase(value: $vm.policyTitle, label: "eg., Overtime rule for student")
        }
        .padding()
        .background(sectionBackground)
        .overlay(sectionBorder)
        .cornerRadius(16)
    }
    
    private var policyDescriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(languageManager.localizedString(forKey: fieldTitle))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            
            descriptionEditor
        }
        .padding()
        .background(sectionBackground)
        .overlay(sectionBorder)
        .cornerRadius(16)
    }
    
    private var descriptionEditor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $vm.policySubTitle)
                .frame(minHeight: 120)
                .padding(8)
                .overlay(editorBorder)
            
            if vm.policySubTitle.isEmpty {
                Text(languageManager.localizedString(forKey: placeholder))
                    .foregroundStyle(.gray)
                    .padding(16)
                    .allowsHitTesting(false)
            }
        }
    }
    
    private var editorBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(colorScheme == .dark ? Color.white.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1)
    }
    
    private var policyRulesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            policyRulesHeader
            policyRulesList
        }
        .padding()
        .background(sectionBackground)
        .overlay(sectionBorder)
        .cornerRadius(16)
    }
    
    private var policyRulesHeader: some View {
        HStack {
            Text(languageManager.localizedString(forKey: "Policy Rules(\(vm.policyRule.count))"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            Spacer()
            PrimaryButton(
                title: "Add Rule",
                isInfinity: false,
                action: { isShowPopup = true }
            )
        }
    }
    
    @ViewBuilder
    private var policyRulesList: some View {
        if vm.policyRule.isEmpty {
            emptyState
        } else {
            VStack(spacing: 10) {
                ForEach(vm.policyRule.indices, id: \.self) { index in
                    PolicyItemCard(
                        item: vm.policyRule[index],
                        onDelete: { vm.removePolicyItem(at: index) }
                    )
                }
            }
        }
    }
    
    private var emptyState: some View {
        Text(languageManager.localizedString(forKey: "No policy rules added yet"))
            .foregroundStyle(.gray)
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
    }
    
    @ViewBuilder
    private var saveButton: some View {
        if existingRule != nil {
            // Show delete button on left and update button on right when editing
            HStack(spacing: 12) {
                // Delete Button - Deletes the entire rule
                Button(action: {
                    if let ruleId = existingRule?.ruleID {
                        NativeAlertManager.shared.showDestructive(
                            title: languageManager.localizedString(forKey: "Delete Rule"),
                            message: languageManager.localizedString(forKey: "Are you sure you want to delete this entire rule? This action cannot be undone."),
                            destructiveTitle: languageManager.localizedString(forKey: "Delete"),
                            cancelTitle: languageManager.localizedString(forKey: "Cancel"),
                            destructiveAction: {
                                Task {
                                    await vm.deleteRule(ruleId: ruleId, onSuccess: {
                                        // Navigate back after successful deletion
                                        dismiss()
                                        // Refresh the rules list in parent view
                                        onRuleDeleted?()
                                    })
                                }
                            }
                        )
                    }
                }) {
                    Text(languageManager.localizedString(forKey: "Delete"))
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                }
                
                // Update Button
                PrimaryButton(title: "Update rule", action: {
                    Task {
                        if let ruleId = existingRule?.ruleID {
                            await vm.updateRule(
                                ruleId: ruleId,
                                ruleFor: ruleFor ?? "",
                                genId: genId ?? "",
                                ruleType: title,
                                icon: icon,
                                onSuccess: {
                                    // Dismiss after successful update
                                    dismiss()
                                    // Refresh the rules list in parent view
                                    onRuleDeleted?()
                                }
                            )
                        }
                    }
                })
                .disabled(isSaveDisabled)
                .opacity(isSaveDisabled ? 0.5 : 1.0)
            }
        } else {
            // Show only save button when creating new rule
            PrimaryButton(title: "Save rule", action: {
                Task {
                    await vm.createRule(
                        ruleFor: ruleFor ?? "",
                        genId: genId ?? "",
                        ruleType: title,
                        icon: icon,
                        onSuccess: {
                            // Dismiss after successful save
                            dismiss()
                        }
                    )
                }
            })
            .disabled(isSaveDisabled)
            .opacity(isSaveDisabled ? 0.5 : 1.0)
        }
    }
    
    private var isSaveDisabled: Bool {
        vm.policyTitle.isEmpty || vm.policyRule.isEmpty
    }
    
    private var sectionBackground: some View {
        colorScheme == .dark ? Color.clear : Color.white
    }
    
    private var sectionBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
    }
}

// MARK: - Policy Item Card
struct PolicyItemCard: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    let item: PolicyItem
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            iconView
            contentView
            Spacer()
            deleteButton
        }
        .padding()
        .background(cardBackground)
        .cornerRadius(12)
    }
    
    private var iconView: some View {
        Image(item.icon ?? "time")
            .resizable()
            .scaledToFit()
            .frame(width: 24, height: 24)
    }
    
    private var contentView: some View {
        Text(item.policyContent ?? "")
            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
            .foregroundColor(colorScheme == .dark ? .white : .black)
            .fixedSize(horizontal: false, vertical: true)
    }
    
    private var deleteButton: some View {
        Button(action: onDelete) {
            Image(systemName: "trash")
                .foregroundColor(.red)
                .font(.subheadline)
        }
    }
    
    private var cardBackground: some View {
        colorScheme == .dark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.1)
    }
}

// MARK: - Add Policy Item Sheet
struct AddPolicyItemSheet: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: GenerationViewModel
    
    @State private var selectedIcon: String = "time"
    @State private var content: String = ""
    
    let iconOptions = [
        ("time", "Time"),
        ("check-in_wrong", "Check-In Wrong"),
        ("check-incheck-out_before", "Early Leave"),
        ("late", "Late"),
        ("leave", "Leave"),
        ("overtime", "Overtime"),
        ("attendance_warning", "Warning"),
        ("check_in_out", "Check In/Out")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                sheetBackground
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        iconSelectionSection
                        contentInputSection
                        addButton
                    }
                    .padding()
                }
            }
            .navigationTitle(languageManager.localizedString(forKey: "Add Policy Item"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString(forKey: "Cancel")) {
                        dismiss()
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large, .medium])
    }
    
    // MARK: - Subviews
    
    private var sheetBackground: some View {
        Color.background.ignoresSafeArea(.all)
    }
    
    private var iconSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageManager.localizedString(forKey: "Select Icon"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            
            iconGrid
        }
        .padding()
        .background(sectionBackground)
        .overlay(sectionBorder)
        .cornerRadius(16)
    }
    
    private var iconGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 12) {
            ForEach(iconOptions, id: \.0) { icon in
                IconOptionButton(
                    icon: icon.0,
                    label: icon.1,
                    isSelected: selectedIcon == icon.0,
                    action: { selectedIcon = icon.0 }
                )
            }
        }
    }
    
    private var contentInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(languageManager.localizedString(forKey: "Policy Content"))
                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
            
            contentEditor
        }
        .padding()
        .background(sectionBackground)
        .overlay(sectionBorder)
        .cornerRadius(16)
    }
    
    private var contentEditor: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $content)
                .frame(minHeight: 150)
                .padding(8)
                .overlay(editorBorder)
            
            if content.isEmpty {
                contentPlaceholder
            }
        }
    }
    
    private var editorBorder: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(colorScheme == .dark ? Color.white.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1)
    }
    
    private var contentPlaceholder: some View {
        Text(languageManager.localizedString(forKey: "Enter policy content here..."))
            .foregroundStyle(.gray)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .allowsHitTesting(false)
    }
    
    private var addButton: some View {
        PrimaryButton(title: "Add Policy Item", action: {
            viewModel.addPolicyItem(icon: selectedIcon, content: content)
            dismiss()
        })
        .disabled(content.isEmpty)
        .opacity(content.isEmpty ? 0.5 : 1.0)
    }
    
    private var sectionBackground: some View {
        colorScheme == .dark ? Color.clear : Color.white
    }
    
    private var sectionBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
    }
}

// MARK: - Icon Option Button
struct IconOptionButton: View {
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                    .foregroundColor(isSelected ? .white : .blue)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(textColor)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .cornerRadius(12)
            .overlay(borderOverlay)
        }
    }
    
    private var textColor: Color {
        isSelected ? .white : (colorScheme == .dark ? .white : .black)
    }
    
    private var backgroundColor: Color {
        isSelected ? .blue : (colorScheme == .dark ? Color.gray.opacity(0.2) : Color.gray.opacity(0.1))
    }
    
    private var borderOverlay: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
    }
}

// MARK: - Rule Card View
struct RuleCardView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    
    let icon: String
    let title: String
    let description: String
    let policyItems: [RuleModelPolicyItem]
    let ruleType: String
    let generationName: String
    
    @State private var isExpanded: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 42, height: 42)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Text(description)
                        .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    
                    HStack(spacing: 8) {
                        Text(ruleType)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(6)
                        
                        Text(generationName)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(.gray)
            }
            
            if isExpanded && !policyItems.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                        .padding(.vertical, 4)
                    
                    ForEach(policyItems.indices, id: \.self) { index in
                        HStack(alignment: .top, spacing: 12) {
                            Image(policyItems[index].icon ?? "time")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                            
                            Text(policyItems[index].content ?? "")
                                .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .body).pointSize))
                                .foregroundColor(colorScheme == .dark ? .white : .black)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .padding()
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .cornerRadius(16)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) {
                isExpanded.toggle()
            }
        }
    }
}

// MARK: - Add New Rule Sheet
struct AddNewRuleSheet: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @Environment(\.dismiss) var dismiss
    
    var genId: String?
    var ruleFor: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.background.ignoresSafeArea(.all)
                ScrollView {
                    VStack(spacing: 0) {
                        NavigationLink(destination: RuleEditorScreen(
                            title: "Set Overtime Rule",
                            fieldTitle: "Overtime rule",
                            icon: "overtime",
                            placeholder: "Add your overtime rule",
                            genId: genId,
                            ruleFor: ruleFor
                        )) {
                            RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit overtime rule")
                        }
                        Divider()
                            .frame(height: 0.6)
                            .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))

                        NavigationLink(destination: RuleEditorScreen(
                            title: "Set Attendance Rule",
                            fieldTitle: "Attendance rule",
                            icon: "attendance_warning",
                            placeholder: "Add your attendance rule",
                            genId: genId,
                            ruleFor: ruleFor
                        )) {
                            RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
                        }
                        Divider()
                            .frame(height: 0.6)
                            .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))

                        NavigationLink(destination: RuleEditorScreen(
                            title: "Set Permission Rule",
                            fieldTitle: "Permission rule",
                            icon: "leave",
                            placeholder: "Add your permission rule",
                            genId: genId,
                            ruleFor: ruleFor
                        )) {
                            RulesRow(title: "Set Permission Rule", subtitle: "Set and edit permission rule")
                        }
                        Divider()
                            .frame(height: 0.6)
                            .background(colorScheme == .light ? Color.gray : Color.white.opacity(0.3))
                        
                        NavigationLink(destination: RuleEditorScreen(
                            title: "Set Checkin/Checkout Rule",
                            fieldTitle: "Set Checkin/Checkout Rule",
                            icon: "check_in_out",
                            placeholder: "Add your checkin/checkout rule",
                            genId: genId,
                            ruleFor: ruleFor
                        )) {
                            RulesRow(title: "Set checkin/checkout Rule", subtitle: "Set and edit checkin/checkout rule")
                        }
                    }
                    .padding()
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
                    }
                    .background(colorScheme == .dark ? Color.clear : Color.white)
                    .cornerRadius(16)
                    .padding()
                }
            }
            .navigationTitle(Text(languageManager.localizedString(forKey: "Add New Rule")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString(forKey: "Cancel")) {
                        dismiss()
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large, .medium])
    }
}

#Preview {
    RuleEditorScreen(
        title: "Set Overtime Rule",
        fieldTitle: "Overtime rule",
        icon: "", placeholder: "Add your overtime rule"
    )
    .environmentObject(LanguageManager.shared)
}
