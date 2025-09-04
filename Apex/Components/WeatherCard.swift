import SwiftUI

struct WeatherCard: View {
    @EnvironmentObject var locationManager: LocationManager
    @State private var weatherData: WeatherData?
    @State private var isLoading = true
    
    var body: some View {
        VStack(spacing: 16) {
            if isLoading {
                loadingView
            } else if let weather = weatherData {
                weatherContent(weather)
            } else {
                unavailableView
            }
        }
        .padding(20)
        .background(Color.apexSurface)
        .cornerRadius(16)
        .onAppear {
            loadWeatherData()
        }
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        HStack {
            ProgressView()
                .scaleEffect(0.8)
            
            Text("Loading conditions...")
                .font(.apexLabelMedium)
                .foregroundColor(.apexTextSecondary)
        }
        .frame(height: 60)
    }
    
    // MARK: - Weather Content
    
    private func weatherContent(_ weather: WeatherData) -> some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Conditions")
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextPrimary)
                    
                    if let resort = locationManager.currentResort {
                        Text(resort.name)
                            .font(.apexLabelMedium)
                            .foregroundColor(.apexTextSecondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: weatherIcon(for: weather.condition))
                            .font(.title)
                            .foregroundColor(weatherColor(for: weather.condition))
                        
                        Text("\(Int(weather.temperature))°C")
                            .font(.apexDisplaySmall)
                            .fontWeight(.bold)
                            .foregroundColor(.apexTextPrimary)
                    }
                    
                    Text(weather.condition)
                        .font(.apexLabelMedium)
                        .foregroundColor(.apexTextSecondary)
                }
            }
            
            // Weather details grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                WeatherDetailItem(
                    icon: "wind",
                    title: "Wind",
                    value: "\(Int(weather.windSpeed)) km/h",
                    subtitle: weather.windDirection
                )
                
                WeatherDetailItem(
                    icon: "snow",
                    title: "Snow Base",
                    value: "\(Int(weather.snowBase)) cm",
                    subtitle: "Base depth"
                )
                
                WeatherDetailItem(
                    icon: "cloud.snow",
                    title: "New Snow",
                    value: "\(Int(weather.snowfall)) cm",
                    subtitle: "24 hours"
                )
            }
            
            // Visibility
            HStack {
                Image(systemName: "eye")
                    .font(.caption)
                    .foregroundColor(.apexTextTertiary)
                
                Text("Visibility: \(Int(weather.visibility)) km")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
                
                Spacer()
                
                Text("Updated \(formatUpdateTime(weather.lastUpdated))")
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
        }
    }
    
    // MARK: - Unavailable View
    
    private var unavailableView: some View {
        VStack(spacing: 8) {
            Image(systemName: "cloud.slash")
                .font(.title2)
                .foregroundColor(.apexTextTertiary)
            
            Text("Weather data unavailable")
                .font(.apexLabelMedium)
                .foregroundColor(.apexTextSecondary)
            
            Text("Check conditions manually")
                .font(.apexLabelSmall)
                .foregroundColor(.apexTextTertiary)
        }
        .frame(height: 80)
    }
    
    // MARK: - Helper Methods
    
    private func loadWeatherData() {
        // Simulate loading weather data
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // Mock weather data - in real app, this would come from weather API
            weatherData = WeatherData(
                temperature: -8.0,
                windSpeed: 15.0,
                windDirection: "NW",
                visibility: 10.0,
                snowfall: 5.0,
                snowBase: 180.0,
                condition: "Light Snow",
                lastUpdated: Date()
            )
            isLoading = false
        }
    }
    
    private func weatherIcon(for condition: String) -> String {
        switch condition.lowercased() {
        case let str where str.contains("sun"):
            return "sun.max.fill"
        case let str where str.contains("cloud"):
            return "cloud.fill"
        case let str where str.contains("snow"):
            return "snow"
        case let str where str.contains("rain"):
            return "cloud.rain.fill"
        case let str where str.contains("wind"):
            return "wind"
        default:
            return "cloud.sun.fill"
        }
    }
    
    private func weatherColor(for condition: String) -> Color {
        switch condition.lowercased() {
        case let str where str.contains("sun"):
            return .yellow
        case let str where str.contains("cloud"):
            return .gray
        case let str where str.contains("snow"):
            return .blue
        case let str where str.contains("rain"):
            return .blue
        case let str where str.contains("wind"):
            return .gray
        default:
            return .apexAccent
        }
    }
    
    private func formatUpdateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Weather Detail Item

struct WeatherDetailItem: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.apexAccent)
            
            Text(value)
                .font(.apexTitleSmall)
                .fontWeight(.semibold)
                .foregroundColor(.apexTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextSecondary)
                
                Text(subtitle)
                    .font(.apexLabelSmall)
                    .foregroundColor(.apexTextTertiary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weather Data Model

struct WeatherData {
    let temperature: Double // Celsius
    let windSpeed: Double // km/h
    let windDirection: String
    let visibility: Double // km
    let snowfall: Double // cm in last 24h
    let snowBase: Double // cm
    let condition: String
    let lastUpdated: Date
}

// MARK: - Extended Weather Card

struct ExtendedWeatherCard: View {
    let weather: WeatherData
    @State private var showingHourlyForecast = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Current conditions
            WeatherCard()
            
            // Hourly forecast toggle
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showingHourlyForecast.toggle()
                }
            }) {
                HStack {
                    Text("24-Hour Forecast")
                        .font(.apexTitleMedium)
                        .foregroundColor(.apexTextPrimary)
                    
                    Spacer()
                    
                    Image(systemName: showingHourlyForecast ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.apexAccent)
                }
                .padding(16)
                .background(Color.apexSurface)
                .cornerRadius(12)
            }
            
            // Hourly forecast
            if showingHourlyForecast {
                hourlyForecastView
            }
        }
    }
    
    private var hourlyForecastView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(mockHourlyForecast, id: \.hour) { forecast in
                    VStack(spacing: 8) {
                        Text(forecast.hour)
                            .font(.apexLabelSmall)
                            .foregroundColor(.apexTextSecondary)
                        
                        Image(systemName: weatherIcon(for: forecast.condition))
                            .font(.title3)
                            .foregroundColor(weatherColor(for: forecast.condition))
                        
                        Text("\(Int(forecast.temperature))°")
                            .font(.apexLabelMedium)
                            .fontWeight(.medium)
                            .foregroundColor(.apexTextPrimary)
                        
                        if forecast.snowChance > 0 {
                            Text("\(forecast.snowChance)%")
                                .font(.apexLabelSmall)
                                .foregroundColor(.blue)
                        }
                    }
                    .frame(width: 60)
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 12)
        .background(Color.apexSurface)
        .cornerRadius(12)
    }
    
    private func weatherIcon(for condition: String) -> String {
        // Same implementation as WeatherCard
        switch condition.lowercased() {
        case let str where str.contains("sun"):
            return "sun.max.fill"
        case let str where str.contains("cloud"):
            return "cloud.fill"
        case let str where str.contains("snow"):
            return "snow"
        default:
            return "cloud.sun.fill"
        }
    }
    
    private func weatherColor(for condition: String) -> Color {
        // Same implementation as WeatherCard
        switch condition.lowercased() {
        case let str where str.contains("sun"):
            return .yellow
        case let str where str.contains("cloud"):
            return .gray
        case let str where str.contains("snow"):
            return .blue
        default:
            return .apexAccent
        }
    }
}

// MARK: - Mock Data

struct HourlyForecast {
    let hour: String
    let temperature: Double
    let condition: String
    let snowChance: Int
}

private let mockHourlyForecast: [HourlyForecast] = [
    HourlyForecast(hour: "Now", temperature: -8, condition: "Snow", snowChance: 80),
    HourlyForecast(hour: "1 PM", temperature: -7, condition: "Snow", snowChance: 75),
    HourlyForecast(hour: "2 PM", temperature: -6, condition: "Cloudy", snowChance: 40),
    HourlyForecast(hour: "3 PM", temperature: -5, condition: "Cloudy", snowChance: 20),
    HourlyForecast(hour: "4 PM", temperature: -6, condition: "Snow", snowChance: 60),
    HourlyForecast(hour: "5 PM", temperature: -8, condition: "Snow", snowChance: 85)
]

#Preview {
    VStack(spacing: 20) {
        WeatherCard()
        
        ExtendedWeatherCard(
            weather: WeatherData(
                temperature: -8.0,
                windSpeed: 15.0,
                windDirection: "NW",
                visibility: 10.0,
                snowfall: 5.0,
                snowBase: 180.0,
                condition: "Light Snow",
                lastUpdated: Date()
            )
        )
    }
    .padding()
    .background(Color.apexBackground)
    .environmentObject(LocationManager())
}
