import { LightningElement, api } from 'lwc';

export default class WeatherForecast extends LightningElement {
    @api forecast;
    // add dynamic class(first card active)
    get formattedForecast() {
        console.log('Forecast received in child:', this.forecast);

        if (!this.forecast || this.forecast.length === 0) {
            return [];
        }

        return this.forecast.map((item, index) => {
            return {
                ...item,
                cardClass: index === 0 ? 'forecast-card active' : 'forecast-card',
                dayName: this.getDayName(item.Dailydate)
            };
        });
    }

    get hasForecast() {
        return this.formattedForecast.length > 0;
    }

    // convert yyyy-mm-dd to day name
  getDayName(dateStr) {
        if (!dateStr) return '';

        const date = new Date(dateStr);
        return date.toLocaleDateString('en-US', { weekday: 'short' });
    }
}