public with sharing class WeatherService {
    private static final String API_KEY='105d73d2ae361acbfc1ef28e20d9e61a';

   @AuraEnabled(cacheable=true)
   public static Map<String,Decimal>resolveGeo(String input){
    // validate input get or  not
    if(String.isBlank(input)){
        throw new AuraHandledException('Please enter city or pincode');
    }
    // prepare HTTP request
    Http http = new Http();
    HttpRequest req = new HttpRequest();
    String endpoint;

    // check if input is numeric (pincode) or alphabetic (city)
    if(Pattern.matches('\\d{5,6}', input)){
        // uses ZIP geo api
        endpoint= 'callout:OpenWeatherAPI/geo/1.0/zip' +
            '?zip=' + input + ',IN' +
            '&appid=' + API_KEY;
    }else{
        // otherwise, use city name geo api
         endpoint =
            'callout:OpenWeatherAPI/geo/1.0/direct' +
            '?q=' + EncodingUtil.urlEncode(input, 'UTF-8') +
            '&limit=1' +
            '&appid=' + API_KEY;
    }
    System.debug('Geo API Endpoint: ' + endpoint);

    // 5️⃣ Configure request
    req.setEndpoint(endpoint);
    req.setMethod('GET');

    // 6️⃣ Send request
    HttpResponse res = http.send(req);

    // 7️⃣ Check HTTP status
    if (res.getStatusCode() != 200) {
        throw new AuraHandledException('Location not found');
    }

    System.debug('Geo API Raw Response: ' + res.getBody());
    // 8️⃣ Parse response
    Object data=JSON.deserializeUntyped(res.getBody());
   Map<String,Object>item;

    System.debug('Parsed Geo Data: ' + data);

   if(data instanceof List<Object>){
      item=(Map<String,Object>)((List<Object>)data)[0];
   }else{
    item=(Map<String,Object>)data;
   }

    //get lat and lon
    Decimal lat= (Decimal)item.get('lat');  
    Decimal lon= (Decimal)item.get('lon');
   System.debug('Latitude: ' + lat);
    System.debug('Longitude: ' + lon);


    Map<String,Decimal>coords=new Map<String,Decimal>{
        'lat' => lat,
        'lon' => lon
    };
    return coords;
 }

//  fether weather after get lat and lon
@AuraEnabled
 public static weatherWrapper fetchWeather(Decimal lat, Decimal lon, String mode){
   
    // ✅ STEP 0: Create wrapper object (ADDED)
    // This wrapper will be sent back to LWC
    weatherWrapper wrapper = new weatherWrapper();

    // http client used to make external api call
    Http http=new Http();
    HttpRequest req=new HttpRequest();
    String endpoint;
    endpoint= 'callout:OpenWeatherAPI/data/2.5/weather?lat=' +
            lat + '&lon=' + lon + '&units=metric&appid=' + API_KEY;

    System.debug('Weather API Endpoint: ' + endpoint);        
    req.setEndpoint(endpoint);
   req.setMethod('GET');
   
       // Send request and wait for response
       HttpResponse res = http.send(req);
       if(res.getStatusCode()!=200){
        throw new AuraHandledException('Unable to fetch current weather data'); 
       }
        System.debug(res.getBody());
         // Parse current weather data
         Map<String,Object>currentData=(Map<String, Object>)JSON.deserializeUntyped(res.getBody());

         System.debug('Parsed Weather JSON: ' + currentData);

          // Create current weather object
         weatherWrapper.CurrentWeather current=new weatherWrapper.CurrentWeather();

            // currentData.get('main') → Map containing temp & humidity
          Map<String, Object> main=(Map<String, Object>)currentData.get('main');

        //   get temp and humidity from main
        current.temperature= (Decimal)main.get('temp');
        current.humidity= (Decimal)main.get('humidity');
        
        // get weather condition from weather array
        List<Object> weatherList=(List<Object>)currentData.get('weather');
        if(!weatherList.isEmpty()){
            Map<String,Object> weatherCondition=(Map<String,Object>)weatherList[0];
            current.condition=(String)weatherCondition.get('description');
        }
        // get wind speed from wind map
       Map<String,Object>wind =(Map<String,Object>)currentData.get('wind');
       current.windSpeed=(Decimal)wind.get('speed');
         // get location(city) name
         current.location=(String)currentData.get('name');

         
       // ✅ STEP 1: Attach current weather to wrapper (ADDED)
        wrapper.current = current;

        System.debug('Final Current Weather Wrapper: ' + wrapper.current);

        // ✅ STEP 2: Return wrapper to LWC (ADDED)
        return wrapper;
 }

//  forast weather
@AuraEnabled
public static weatherWrapper fetchForecast(Decimal lat, Decimal lon){
    // Create wrapper object
    weatherWrapper wrapper = new weatherWrapper();
    
    Http http=new Http();
    HttpRequest req=new HttpRequest();
    String endpoint;
   endpoint= 'callout:OpenWeatherAPI/data/2.5/forecast' +
        '?lat=' + lat +
        '&lon=' + lon +
        '&units=metric' +
        '&appid=' + API_KEY;
    System.debug('Forecast API Endpoint: ' + endpoint);        
    req.setEndpoint(endpoint);
  req.setMethod('GET');
    // Send request and wait for response
    HttpResponse res=http.send(req);
    if(res.getStatusCode()!=200){
        throw new AuraHandledException('Unable to fetch forecast data');
    }
    
    // Parse forecast data
    Map<String,Object>forecastData=(Map<String, Object>)JSON.deserializeUntyped(res.getBody());
    System.debug('Parsed Forecast JSON: ' + forecastData);

    // Create list to hold forecast weather objects
   List<Object>listData =(List<Object>)forecastData.get('list');

    wrapper.forecast = new List<weatherWrapper.ForecastWeather>();

    // Prepare forecast list
    // Store unique dates
Set<String> addedDates = new Set<String>();

// We want 5 days: Today + next 3 days
for (Object obj : listData) {

    Map<String, Object> item = (Map<String, Object>)obj;

    // Extract date from dt_txt (yyyy-MM-dd)
    String dateTimeGet = (String)item.get('dt_txt');
    String dateOnly = dateTimeGet.substring(0, 10);

    // Skip if date already added
    if (addedDates.contains(dateOnly)) {
        continue;
    }

    weatherWrapper.ForecastWeather fw =
        new weatherWrapper.ForecastWeather();

    Map<String, Object> main =
        (Map<String, Object>)item.get('main');

    fw.maxTemp = (Decimal)main.get('temp_max');
    fw.humidity = (Decimal)main.get('humidity');
    fw.Dailydate = dateOnly; // 👈 Daily date

    List<Object> wList =
        (List<Object>)item.get('weather');
    
     if (!wList.isEmpty()) {
        fw.condition =
            (String)((Map<String,Object>)wList[0]).get('description');
    }

    wrapper.forecast.add(fw);
    addedDates.add(dateOnly);

    // Stop after 4 days
    if (wrapper.forecast.size() == 5) {
        break;
    }
}

    System.debug('Final Forecast Weather Wrapper: ' + wrapper.forecast);

    return wrapper;
}
}