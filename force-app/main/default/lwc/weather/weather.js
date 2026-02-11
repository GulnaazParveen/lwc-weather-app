import { LightningElement } from 'lwc';
import fetchWeather from '@salesforce/apex/WeatherService.fetchWeather';
import resolveGeo from '@salesforce/apex/WeatherService.resolveGeo';
import fetchForecast from '@salesforce/apex/WeatherService.fetchForecast';
import skybg from '@salesforce/resourceUrl/skybg';

export default class Weather extends LightningElement {

    mode = 'simple';

    currentWeather = null;
    forecast = [];

    lastLat = null;
    lastLon = null;

    // Background image
    get appBackgroundStyle() {
        return `background-image: url(${skybg});`;
    }

    async handleSearch(event) {
        try {
            let lat, lon;
            const data = event.detail;

            console.log("Search Data:", data);

            // CASE 1: Direct lat/lon
            if (data.lat && data.lon) {
                lat = Number(data.lat);
                lon = Number(data.lon);
            }

            // CASE 2: City / Pincode
            else if (data.text && data.text.trim()) {
                const input = data.text.trim();

                if (/[A-Za-z]/.test(input) || /^\d{5,6}$/.test(input)) {
                    const geoResponse = await resolveGeo({ input });

                    if (!geoResponse?.lat || !geoResponse?.lon) {
                        this.showError('Unable to resolve location.');
                        return;
                    }

                    lat = Number(geoResponse.lat);
                    lon = Number(geoResponse.lon);
                } else {
                    this.showError('Enter valid city or pincode.');
                    return;
                }
            } else {
                this.showError('Enter location details.');
                return;
            }

            // Safety check
            if (isNaN(lat) || isNaN(lon)) {
                this.showError('Invalid latitude or longitude');
                return;
            }

            // ✅ STORE last searched location (IMPORTANT)
            this.lastLat = lat;
            this.lastLon = lon;

            // Fetch current weather
            const weatherResponse = await fetchWeather({ lat, lon });

            if (!weatherResponse?.current) {
                this.showError('Weather data not available');
                return;
            }

            this.currentWeather = weatherResponse.current;

            // Fetch forecast only if advanced
            if (this.mode === 'advanced') {
                const forecastResponse = await fetchForecast({ lat, lon });

                // Handle both return types safely
                this.forecast = forecastResponse?.forecast || forecastResponse || [];
            } else {
                this.forecast = [];
            }

        } catch (error) {
            this.showError(
                error?.body?.message
                    ? 'Error: ' + error.body.message
                    : 'Unexpected error occurred'
            );
        }
    }

    async handleModeChange(event) {
        this.mode = event.detail;

        console.log("Mode changed to:", this.mode);

        // If switching to advanced and location exists
        if (this.mode === 'advanced' && this.lastLat && this.lastLon) {
            const forecastResponse = await fetchForecast({
                lat: this.lastLat,
                lon: this.lastLon
            });

            this.forecast = forecastResponse?.forecast || forecastResponse || [];
        }

        // If switching back to simple
        if (this.mode === 'simple') {
            this.forecast = [];
        }
    }

    showError(message) {
        console.error(message);
        this.currentWeather = null;
        this.forecast = [];
    }
}
