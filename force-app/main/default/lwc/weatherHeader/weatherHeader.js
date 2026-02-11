import { LightningElement } from 'lwc';

export default class WeatherHeader extends LightningElement {
   
   handleChangeEvent(event) {
        const value = event.target.value;
        console.log('city or pincode', value);
        this.dispatchEvent(
            new CustomEvent('search', {
                detail: { text: value }
            })
        );
    }

    handleMode(event) {
        const mode = event.target.dataset.mode;
        console.log('mode', mode);
        this.dispatchEvent(
            new CustomEvent('modechange', {
                detail: mode
            })
        );
    }
}
