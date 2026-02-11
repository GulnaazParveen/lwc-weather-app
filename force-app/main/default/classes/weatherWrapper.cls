public with sharing class weatherWrapper {
   @AuraEnabled public CurrentWeather current;
   @AuraEnabled public List<ForecastWeather> forecast;

   public class CurrentWeather {
       @AuraEnabled public Decimal temperature;
       @AuraEnabled public String condition;
       @AuraEnabled public Decimal humidity;
       @AuraEnabled public Decimal windSpeed;
       @AuraEnabled public String location;
   }
  public class ForecastWeather {
       @AuraEnabled public String Dailydate;
       @AuraEnabled public Decimal maxTemp;
       @AuraEnabled public String condition;
      @AuraEnabled public Decimal humidity;
   }
}