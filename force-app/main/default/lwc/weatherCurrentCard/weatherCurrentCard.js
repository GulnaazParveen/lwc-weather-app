import { LightningElement,api } from 'lwc';
import bgSunny from '@salesforce/resourceUrl/bgSunny';

export default class WeatherCurrentCard extends LightningElement {
     @api weather;
    get currentWeatherBg() {
        return `
            background-image: linear-gradient(
                rgba(0, 0, 0, 0.25),
                rgba(0, 0, 0, 0.25)
            ), url(${bgSunny});
            background-size: cover;
            background-position: center;
            background-repeat: no-repeat;
        `;
    }
}
