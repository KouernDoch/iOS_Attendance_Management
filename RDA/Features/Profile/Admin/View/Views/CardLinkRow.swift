import SwiftUI

struct CardLinkRow: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    
    var body: some View {
        NavigationLink(destination: GenerationListView()) {
            HStack(spacing: 12){
                ListItem(icon: "setRule", name: "Set Rules", description: "You can set your rules", size: 27)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.gra)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .padding()
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(colorScheme == .dark ? Color.gray.opacity(0.5) : Color.clear, lineWidth: 2)
        }
        .background(colorScheme == .dark ? Color.clear : Color.white)
        .cornerRadius(16)
    }
}


#Preview {
    SetRule()
        .environmentObject(LanguageManager.shared)
}


struct GenerationListView: View {
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    @StateObject var vm = GenerationViewModel()
    var body: some View {
        ZStack{
            Color.background.ignoresSafeArea()
            VStack{
                ScrollView{
                    if vm.isLoading{
                        ForEach(0...10, id: \.self){ index in
                            SkeletonPolicyView()
                        }
                        .padding(.horizontal)
                    } else if let gens = vm.response?.payload {
                        ForEach(gens, id: \.generationID){ gen in
                        VStack(spacing: 16){
                            NavigationLink(destination:
                                            SetRulesView(genId: gen.generationID)
                                .environmentObject(vm)
                            ) {
                                GenerationRowView(generationName: gen.generationName)
                                        .buttonStyle(PlainButtonStyle())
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
                        }
                    }else if let error = vm.errorMessage{
                        ErrorMessage(message: error)
                    }
                }
                Spacer()
            }
            .scrollIndicators(.hidden)
            .refreshable {
                await vm.loadGenerations()
            }
        }
        .task {
            await vm.loadGenerations()
        }
    }
}

struct GenerationRowView: View {
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    var generationName: String?
    var body: some View {
        HStack(spacing: 12){
            ListItem(icon: "", name: generationName ?? "" , description: "Select generation", size: 27)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.gra)
        }
    }
}

@MainActor
class GenerationViewModel: ObservableObject{
    @Published var response: GenerationModel?
    @Published var createRuleResponse: CreateRuleResponse?
    
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    private var loadTask: Task<Void, Never>?
    
    func createRule(ruleFor: String, genId: String) async{
        let rulePolicyItems = RuleModelPolicyItem(icon: "icon", content: "content")
        let ruleInfor = RuleModelRuleInfo(icon: "icon", policyItems: [rulePolicyItems], policyTitle: "", policyDescription: "Des")
        let ruleRequest = RuleRequest(generationID: genId, ruleInfo: ruleInfor, ruleType: "")
        do{
            let response = try await
            RuleService.shared.createRule(ruleRequest: ruleRequest)
            if response.status == "OK"{
                createRuleResponse = response
            }
            isLoading = false
        }catch{
            isLoading = false
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    
    func loadGenerations() async {
        loadTask?.cancel()
        loadTask = Task {
            isLoading = true
            do {
                let result = try await GenerationService.shared.getAllGeneration()
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                if result.status == "OK" {
                    response = result
                } else {
                    errorMessage = "Unexpected status: \(result.status)"
                }
            } catch {
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
