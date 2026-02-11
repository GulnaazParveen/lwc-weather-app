import { LightningElement } from 'lwc';

export default class WeatherLocationInput extends LightningElement {
   lat;
    lon;

    handleLat(event) {
        this.lat = event.target.value;
    }

    handleLon(event) {
        this.lon = event.target.value;
    }
get disableButton() {
  return !this.lat || !this.lon;
}
    handleGetWeather() {
        this.dispatchEvent(
            new CustomEvent('search', {
                detail: {
                    lat: this.lat,
                    lon: this.lon
                }
            })
        );
    }
}
