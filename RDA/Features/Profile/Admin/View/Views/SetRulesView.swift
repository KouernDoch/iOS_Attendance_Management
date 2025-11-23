//import SwiftUI
//
//struct SetRulesView: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme : ColorScheme
//    @EnvironmentObject var vm: GenerationViewModel
//    var ruleFor: String?
//    var genId: String?
//    var body: some View {
//        ZStack{
//            Color.background.ignoresSafeArea(.all)
//            ScrollView{
//                VStack(alignment: .leading, spacing: 12){
//                    VStack(spacing: 0) {
//                        NavigationLink(destination: RuleEditorScreen(title: "Set Overtime Rule", fieldTitle: "Overtime rule", placeholder: "Add your overtime rule", genId: genId, ruleFor: ruleFor)
//                        ) {
//                            RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit permission rule")
//                        }
//                        Divider()
//                        NavigationLink(destination: RuleEditorScreen(title: "Set Attendance Rule", fieldTitle: "Attendance rule", placeholder: "Add your attendance rule")
//                        ) {
//                            RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
//                        }
//                        Divider()
//                        NavigationLink(destination: RuleEditorScreen(title: "Set Permission Rule", fieldTitle: "Permission rule", placeholder: "Add your permission rule")
//                        ) {
//                            RulesRow(title: "Set Permission Rule", subtitle: "Set and edit overtime rule")
//                        }
//                        Divider()
//                        NavigationLink(destination: RuleEditorScreen(title: "Set Checkin/Checkout Rule", fieldTitle: "Set Checkin/Checkout Rule", placeholder: "Add your checkin/checkout rule")
//                        ) {
//                            RulesRow(title: "Set checkin/checkout Rule", subtitle: "Set and edit checkin/checkout rule")
//                        }
//                    }
//                    .padding()
//                    .overlay {
//                        RoundedRectangle(cornerRadius: 16)
//                            .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
//                    }
//                    .background(colorScheme == .dark ? Color.clear : Color.white)
//                    .cornerRadius(16)
//                    .padding(.horizontal)
//                }
//            }
//        }
//        .navigationTitle(Text(languageManager.localizedString(forKey: "Set Rules")))
//        .navigationBarTitleDisplayMode(.inline)
//    }
//}
//
//struct RulesRow: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @EnvironmentObject var vm: GenerationViewModel
//    let title: String
//    let subtitle: String
//    var body: some View {
//        HStack(spacing: 12){
//            VStack(alignment: .leading, spacing: 6){
//                Text(languageManager.localizedString(forKey: title))
//                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
//                    .foregroundColor(Color.blac)
//                Text(languageManager.localizedString(forKey: subtitle))
//                    .foregroundStyle(.gray)
//                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//            }
//            Spacer()
//            Image(systemName: "chevron.right")
//                .font(.caption)
//                .foregroundStyle(Color.gra)
//        }
//        .padding()
//    }
//}
//
//#Preview{
//    RuleEditorScreen(title: "Hello", fieldTitle: "New", placeholder: "Hooo")
//        .environmentObject(LanguageManager.shared)
//}
//
//struct RuleEditorScreen: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme: ColorScheme
//    @StateObject var vm = GenerationViewModel()
//    
//    let title: String
//    let fieldTitle: String
//    let placeholder: String
//    @State private var text: String = ""
//    var genId: String?
//    var ruleFor: String?
//    @State var isShowPup: Bool = false
//    var body: some View {
//        ZStack{
//            Color.background.ignoresSafeArea(.all)
//            ScrollView{
//                VStack(spacing: 16){
//                    VStack(alignment: .leading, spacing: 8){
//                        VStack(alignment: .leading){
//                            Text(LanguageManager.shared.localizedString(forKey: "policy_title"))
//                                .font(.custom(LanguageManager.shared.getFont(), size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize))
//                            TextFieldBase(value: $vm.policyTitle, label: "eg., Overtime rule for student")
//                        }
//                        .padding()
//                        .buttonStyle(PlainButtonStyle())
//                        .overlay {
//                            RoundedRectangle(cornerRadius: 16)
//                                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
//                        }
//                        .background(colorScheme == .dark ? Color.clear : Color.white)
//                        .cornerRadius(16)
//                         
//                        VStack(alignment: .leading){
//                        Text(languageManager.localizedString(forKey: fieldTitle))
//                            .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .headline).pointSize))
//                            ZStack(alignment: .topLeading){
//                                TextEditor(text: $vm.policySubTitle)
//                                    .frame(minHeight: 120)
//                                    .padding(8)
//                                    .overlay {
//                                        RoundedRectangle(cornerRadius: 16)
//                                            .stroke(colorScheme == .dark ? Color.white.opacity(0.5) : Color.gray.opacity(0.3), lineWidth: 1)
//                                    }
//                            }
//                            .overlay {
//                                RoundedRectangle(cornerRadius: 16)
//                                    .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
//                            }
//                            .background(colorScheme == .dark ? Color.clear : Color.white)
//                            .cornerRadius(16)
//                            
//                            if text.isEmpty {
//                                Text(languageManager.localizedString(forKey: placeholder))
//                                    .foregroundStyle(.gray)
//                                    .padding(16)
//                            }
//                        }
//                        HStack{
//                            Text(LanguageManager.shared.localizedString(forKey: "Policy Rules(\(0)"))
//                            Spacer()
//                            PrimaryButton(title: "Add Rule", isInfinity: false, action: {
//                                isShowPup = true
//                            })
//                        }
//                    }
//                    PrimaryButton(title: "Save rule", action: {
//                        Task{
//                            await vm.createRule(ruleFor: ruleFor ?? "", genId: genId ?? "", ruleType: title)
//                        }
//                    })
//                }
//                .padding()
//            }
//            .navigationTitle(Text(languageManager.localizedString(forKey: title)))
//            .navigationBarTitleDisplayMode(.inline)
//            .sheet(isPresented: $isShowPup) {
//                AddPolicyItemSheet(viewModel: vm)
//            }
//        }
//    }
//}
//#Preview {
//    SetRule()
//        .environmentObject(LanguageManager.shared)
//}
//struct AddPolicyItemSheet: View {
//    @EnvironmentObject var languageManager: LanguageManager
//    @Environment(\.colorScheme) var colorScheme: ColorScheme
//    @Environment(\.dismiss) var dismiss
//    @ObservedObject var viewModel: GenerationViewModel
//    
//    @State private var selectedIcon: String = "time"
//    @State private var content: String = ""
//    
//    let iconOptions = [
//        ("time", "Clock", "clock.fill"),
//        ("check-incheck-out_before", "Check In/Out", "calendar.badge.clock"),
//        ("overtime", "Overtime", "hourglass"),
//        ("info", "Info", "info.circle.fill")
//    ]
//    
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                ScrollView {
//                    VStack(alignment: .leading, spacing: 20) {
//                    }
//                    .padding()
//                }
//            }
//            .navigationTitle(languageManager.localizedString(forKey: "Add Policy Item"))
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    
//                }
//            }
//        }
//        .presentationDragIndicator(.visible)
//        .presentationDetents([.medium])
//    }
//}


import SwiftUI

struct SetRulesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @EnvironmentObject var vm: GenerationViewModel
    var ruleFor: String?
    var genId: String?
    
    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea(.all)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    rulesListSection
                }
            }
        }
        .navigationTitle(Text(languageManager.localizedString(forKey: "Set Rules")))
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var rulesListSection: some View {
        VStack(spacing: 0) {
            NavigationLink(destination: RuleEditorScreen(
                title: "Set Overtime Rule",
                fieldTitle: "Overtime rule",
                placeholder: "Add your overtime rule",
                genId: genId,
                ruleFor: ruleFor
            )) {
                RulesRow(title: "Set Overtime Rule", subtitle: "Set and edit permission rule")
            }
            Divider()
            
            NavigationLink(destination: RuleEditorScreen(
                title: "Set Attendance Rule",
                fieldTitle: "Attendance rule",
                placeholder: "Add your attendance rule",
                genId: genId,
                ruleFor: ruleFor
            )) {
                RulesRow(title: "Set Attendance Rule", subtitle: "Set and edit attendance rule")
            }
            Divider()
            
            NavigationLink(destination: RuleEditorScreen(
                title: "Set Permission Rule",
                fieldTitle: "Permission rule",
                placeholder: "Add your permission rule",
                genId: genId,
                ruleFor: ruleFor
            )) {
                RulesRow(title: "Set Permission Rule", subtitle: "Set and edit overtime rule")
            }
            Divider()
            
            NavigationLink(destination: RuleEditorScreen(
                title: "Set Checkin/Checkout Rule",
                fieldTitle: "Set Checkin/Checkout Rule",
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
        .padding(.horizontal)
    }
}

struct RulesRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(languageManager.localizedString(forKey: title))
                    .font(.custom(languageManager.getFont(), size: UIFont.preferredFont(forTextStyle: .title3).pointSize))
                    .foregroundColor(.black)
                Text(languageManager.localizedString(forKey: subtitle))
                    .foregroundStyle(.gray)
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

// MARK: - Rule Editor Screen
struct RuleEditorScreen: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme: ColorScheme
    @StateObject var vm = GenerationViewModel()
    
    let title: String
    let fieldTitle: String
    let placeholder: String
    var genId: String?
    var ruleFor: String?
    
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
    
    private var saveButton: some View {
        PrimaryButton(title: "Save rule", action: {
            Task {
                await vm.createRule(
                    ruleFor: ruleFor ?? "",
                    genId: genId ?? "",
                    ruleType: title
                )
            }
        })
        .disabled(isSaveDisabled)
        .opacity(isSaveDisabled ? 0.5 : 1.0)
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
        Image(systemName: getSystemIcon(for: item.icon ?? "info"))
            .foregroundColor(.blue)
            .font(.title3)
            .frame(width: 30)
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
    
    private func getSystemIcon(for icon: String) -> String {
        switch icon {
        case "time":
            return "clock.fill"
        case "check-incheck-out_before":
            return "calendar.badge.clock"
        case "overtime":
            return "hourglass"
        default:
            return "info.circle.fill"
        }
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
        ("time", "Clock", "clock.fill"),
        ("check-incheck-out_before", "Check In/Out", "calendar.badge.clock"),
        ("overtime", "Overtime", "hourglass"),
        ("info", "Info", "info.circle.fill")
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
        .presentationDetents([.medium, .large])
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
                    systemIcon: icon.2,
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
    let systemIcon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemIcon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : .blue)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(textColor)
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

#Preview {
    RuleEditorScreen(
        title: "Set Overtime Rule",
        fieldTitle: "Overtime rule",
        placeholder: "Add your overtime rule"
    )
    .environmentObject(LanguageManager.shared)
}
