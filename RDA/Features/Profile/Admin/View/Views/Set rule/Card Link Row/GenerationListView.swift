import SwiftUI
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
                                            setRuleForView(genId: gen.generationID)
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
            .scrollDisabled(vm.isLoading ? true : false)
            .refreshable {
                await vm.loadGenerations()
            }
        }
        .task {
            await vm.loadGenerations()
        }
    }
}


struct setRuleForView: View{
    @EnvironmentObject var vm: GenerationViewModel
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    var genId: String?
    var body: some View{
        ZStack{
            Color.background.ignoresSafeArea(.all)
            ScrollView{
                VStack{
                    NavigationLink(destination: {
                        SetRulesView(ruleFor: "student", genId: genId)
                    }, label: {
                        setRuleForRowView(icon: "rule_for_student" , name: "For Student", description: "Set rule")
                    })
                    NavigationLink(destination: {
                        SetRulesView(ruleFor: "student", genId: genId)
                    }, label: {
                        setRuleForRowView(icon: "rule_for_staff", name: "For Staff", description: "Set rule")
                    })
                }
                Spacer()
            }
        }
    }
}


import SwiftUI
struct setRuleForRowView: View {
    @Environment(\.colorScheme) var colorScheme : ColorScheme
    var icon: String?
    var name: String?
    var description: String?
    var body: some View {
        HStack(spacing: 12){
            ListItem(icon: icon ?? "", name: name ?? "" , description: description ?? "" , size: 27)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.gra)
        }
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
