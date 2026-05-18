import SwiftUI

struct Habit: Identifiable{
    let id = UUID()
    var title: String
    var xp: Int
    var completed: Bool = false
}

struct ContentView: View {

    @State private var name: String = ""
    @State private var priority: String = ""

    @State private var showSheet = false
    @State private var showSheetDelete = false
    @State private var showStats = false

    @State private var deleteName: String = ""

    @State private var habits: [Habit] = []

    @State private var progress = 0

    @State private var showAlert = false
    @State private var showCondit = false

    var body: some View {

        let total = habits.reduce(0){
            $0 + $1.xp
        }

        ZStack{

            LinearGradient(
                colors: [
                    Color.black,
                    Color.blue.opacity(0.7),
                    Color.purple.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack{

                Spacer()

                if habits.isEmpty{

                    VStack(spacing: 15){

                        Image(systemName: "list.bullet.clipboard")
                            .font(.system(size: 70))
                            .foregroundStyle(.white.opacity(0.8))

                        Text("Добавьте задачу")
                            .font(.title2)
                            .foregroundStyle(.white)

                    }

                }

                ForEach(habits.indices, id: \.self){ index in

                    HStack{

                        VStack(alignment: .leading){

                            Text(habits[index].title)
                                .font(.headline)
                                .foregroundStyle(.white)

                            Text("\(habits[index].xp) XP")
                                .foregroundStyle(.white.opacity(0.7))

                        }

                        Spacer()

                        if !habits[index].completed{

                            Button("Completed"){

                                habits[index].completed = true
                                progress += habits[index].xp
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.green.opacity(0.25))
                            .clipShape(Capsule())
                            .foregroundStyle(.white)

                        } else {

                            Button("Discard"){

                                habits[index].completed = false
                                progress -= habits[index].xp
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(.red.opacity(0.25))
                            .clipShape(Capsule())
                            .foregroundStyle(.white)
                        }

                    }
                    .padding()
                    .background(.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white.opacity(0.15))
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)

                }

                if !habits.isEmpty{

                    VStack(spacing: 10){

                        Text("Daily Progress")
                            .foregroundStyle(.white)

                        ProgressView(
                            value: Double(progress),
                            total: Double(total)
                        )
                        .tint(.white)
                        .frame(width: 280)

                    }
                    .padding(.top, 20)

                }

                Spacer()

                HStack{

                    Button{
                        showSheet = true
                    } label: {

                        Image(systemName: "plus")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    Button{
                        showSheetDelete = true
                    } label: {

                        Image(systemName: "trash")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    Button{
                        if !habits.isEmpty{
                            showCondit = true

                        } else {
                            showAlert = true
                        }

                    } label: {

                        Image(systemName: "flag.pattern.checkered")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .sheet(isPresented: $showCondit){
                        VStack{
                            Spacer()
                            Text("Завершить день?")
                            Spacer()
                            HStack{
                                Button(){
                                    showCondit = false
                                    showStats = true
                                    
                                }label:{
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 28, weight: .semibold))
                                }
                                Spacer()
                                Button(){
                                    showCondit = false
                                }label:{
                                    Image(systemName: "xmark")
                                        .font(.system(size: 28, weight: .semibold))
                                    
                                }
                            }
                            .padding(.horizontal, 80)
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 20)

                .background(

                    ZStack{

                        Color.white.opacity(0.08)

                        LinearGradient(
                            colors: [
                                .white.opacity(0.25),
                                .white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                    }

                )

                .background(.ultraThinMaterial)

                .overlay(

                    RoundedRectangle(cornerRadius: 30)
                        .stroke(

                            LinearGradient(
                                colors: [
                                    .white.opacity(0.7),
                                    .white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),

                            lineWidth: 1.5
                        )
                )

                .clipShape(
                    RoundedRectangle(cornerRadius: 30)
                )

                .shadow(
                    color: .black.opacity(0.25),
                    radius: 20,
                    x: 0,
                    y: 10
                )

                .padding(.horizontal, 20)
                .padding(.bottom, 10)

            }

        }

        .alert("Задач еще нет!", isPresented: $showAlert){

        }

        .sheet(isPresented: $showSheet){

            VStack(spacing: 20){

                Text("Новая задача")
                    .font(.title2)

                TextField("Название задачи", text: $name)
                    .textFieldStyle(.roundedBorder)

                TextField("XP", text: $priority)
                    .textFieldStyle(.roundedBorder)

                Button("Add habit"){

                    habits.append(
                        Habit(
                            title: name,
                            xp: Int(priority) ?? 0
                        )
                    )

                    name = ""
                    priority = ""

                    showSheet = false
                }

            }
            .padding()

        }

        .sheet(isPresented: $showSheetDelete){

            VStack(spacing: 20){

                Text("Удалить задачу")
                    .font(.title2)

                TextField("Название задачи", text: $deleteName)
                    .textFieldStyle(.roundedBorder)

                Button("Delete"){
                    
                    let deletedHabits = habits.filter{
                            $0.title == deleteName
                        }

                        for habit in deletedHabits{
                            if habit.completed{
                                progress -= habit.xp
                            }
                        }
                    habits.removeAll{
                        $0.title == deleteName
                    }

                    deleteName = ""

                    showSheetDelete = false
                }

            }
            .padding()

        }

        .sheet(isPresented: $showStats){

            let success = total == 0
            ? 0
            : Int(Double(progress) / Double(total) * 100)

            let uncompleted = habits.filter{
                !$0.completed
            }

            VStack(spacing: 20){

                Text("Статистика")
                    .font(.largeTitle)

                Text("Успешность дня: \(success)%")
                    .font(.title2)

                if !uncompleted.isEmpty{

                    Text("Невыполненные задачи:")
                        .font(.headline)

                    ForEach(uncompleted){ habit in

                        Text("• \(habit.title)")
                    }

                } else {

                    Text("Все задачи выполнены ✅")
                }

            }
            .padding()

        }

    }
}

#Preview {
    ContentView()
}
