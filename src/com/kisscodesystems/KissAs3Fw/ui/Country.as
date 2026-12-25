/**
 * This class is a part of the KissAs3Fw ActionScript framework.
 * See the header comment lines of the
 * com.kisscodesystems.KissAs3Fw.Application
 * The whole framework is available at:
 * https://github.com/kisscodesystems/KissAs3Fw
 * Demo applications:
 * https://github.com/kisscodesystems/KissAs3Dm
 *
 * DESCRIPTION:
 * Country.
 * A list picker of the countries of the world, each of them with the emoji of its flag.
 *
 * MAIN FEATURES:
 * - the 193 member states and the 2 observer states of the United Nations, in
 *   alphabetical order, under their English names
 * - the very first item is the empty one, "Select country...", and it is the selected
 *   one until a country has been selected: it has an empty value and no flag
 * - the value of a country is its name in lowercase letters, with every space replaced
 *   by an underscore: "united_states" for the "United States"
 * - the flag of a country is the emoji "flags_" + that value, a hyphen of it replaced by
 *   an underscore: "flags_timor_leste" for the "Timor-Leste"
 * - the open list displays six countries at the same time by default
 * - a country can be selected by its value as well, a saved one for example
 * - a key released on the open list scrolls it to the next country starting with that
 *   character, and the empty item is left out of that: it asks for a country
 */
package com.kisscodesystems.KissAs3Fw.ui
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import com.kisscodesystems.KissAs3Fw.ui.ListPicker;
  public class Country extends ListPicker
  {
    // the number of the items the open list displays at the same time by default
    public static const NUM_OF_ELEMENTS_DEFAULT:int = 6;
    // the prefix of the emoji names of the flags, the name of their emoji category
    public static const EMOJI_PREFIX:String = "flags_";
    // the English names of the countries, in alphabetical order
    private static const COUNTRY_NAMES:Array = [
      "Afghanistan", "Albania", "Algeria", "Andorra", "Angola", "Antigua and Barbuda", "Argentina",
      "Armenia", "Australia", "Austria", "Azerbaijan", "Bahamas", "Bahrain", "Bangladesh",
      "Barbados", "Belarus", "Belgium", "Belize", "Benin", "Bhutan", "Bolivia",
      "Bosnia and Herzegovina", "Botswana", "Brazil", "Brunei", "Bulgaria", "Burkina Faso",
      "Burundi", "Cambodia", "Cameroon", "Canada", "Cape Verde", "Central African Republic",
      "Chad", "Chile", "China", "Colombia", "Comoros", "Congo", "Costa Rica", "Croatia", "Cuba",
      "Cyprus", "Czechia", "Democratic Republic of the Congo", "Denmark", "Djibouti", "Dominica",
      "Dominican Republic", "Ecuador", "Egypt", "El Salvador", "Equatorial Guinea", "Eritrea",
      "Estonia", "Eswatini", "Ethiopia", "Fiji", "Finland", "France", "Gabon", "Gambia", "Georgia",
      "Germany", "Ghana", "Greece", "Grenada", "Guatemala", "Guinea", "Guinea-Bissau", "Guyana",
      "Haiti", "Honduras", "Hungary", "Iceland", "India", "Indonesia", "Iran", "Iraq", "Ireland",
      "Israel", "Italy", "Ivory Coast", "Jamaica", "Japan", "Jordan", "Kazakhstan", "Kenya",
      "Kiribati", "Kuwait", "Kyrgyzstan", "Laos", "Latvia", "Lebanon", "Lesotho", "Liberia",
      "Libya", "Liechtenstein", "Lithuania", "Luxembourg", "Madagascar", "Malawi", "Malaysia",
      "Maldives", "Mali", "Malta", "Marshall Islands", "Mauritania", "Mauritius", "Mexico",
      "Micronesia", "Moldova", "Monaco", "Mongolia", "Montenegro", "Morocco", "Mozambique",
      "Myanmar", "Namibia", "Nauru", "Nepal", "Netherlands", "New Zealand", "Nicaragua", "Niger",
      "Nigeria", "North Korea", "North Macedonia", "Norway", "Oman", "Pakistan", "Palau",
      "Palestine", "Panama", "Papua New Guinea", "Paraguay", "Peru", "Philippines", "Poland",
      "Portugal", "Qatar", "Romania", "Russia", "Rwanda", "Saint Kitts and Nevis", "Saint Lucia",
      "Saint Vincent and the Grenadines", "Samoa", "San Marino", "Sao Tome and Principe",
      "Saudi Arabia", "Senegal", "Serbia", "Seychelles", "Sierra Leone", "Singapore", "Slovakia",
      "Slovenia", "Solomon Islands", "Somalia", "South Africa", "South Korea", "South Sudan",
      "Spain", "Sri Lanka", "Sudan", "Suriname", "Sweden", "Switzerland", "Syria", "Tajikistan",
      "Tanzania", "Thailand", "Timor-Leste", "Togo", "Tonga", "Trinidad and Tobago", "Tunisia",
      "Turkey", "Turkmenistan", "Tuvalu", "Uganda", "Ukraine", "United Arab Emirates",
      "United Kingdom", "United States", "Uruguay", "Uzbekistan", "Vanuatu", "Vatican City",
      "Venezuela", "Vietnam", "Yemen", "Zambia", "Zimbabwe"
    ];
    /**
     * Constructs the Country object: fills its list up with the empty item and with the
     * countries, and selects that empty item.
     * @param applicationRef the main application reference
     */
    public function Country(applicationRef:Application):void
    {
      super(applicationRef);
      if (application.isTraced(1)) application.trace("<" + this + " Country> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Country> applicationRef: " + applicationRef, 0);
      const labels:Array = [EnumTextKeys.COUNTRY_SELECT()];
      const values:Array = [""];
      const emojis:Array = [""];
      for (var i:int = 0; i < COUNTRY_NAMES.length; i++)
      {
        labels.push(COUNTRY_NAMES[i]);
        values.push(getValueOfName(COUNTRY_NAMES[i]));
        emojis.push(getEmojiOfValue(values[values.length - 1]));
      }
      setIconsAsEmojis(true);
      setNumOfElements(NUM_OF_ELEMENTS_DEFAULT);
      setArrays(labels, values, emojis);
      setSelectedIndex(0, false);
      if (application.isTraced(1)) application.trace("<" + this + " Country> constructed.", 1);
    }
    /**
     * Returns the value of the country of the given English name: the name in lowercase
     * letters, with every space replaced by an underscore.
     * @param name the English name of the country
     * @return the value of that country
     */
    public static function getValueOfName(name:String):String
    {
      return name.toLowerCase().split(" ").join("_");
    }
    /**
     * Returns the emoji type of the flag of the country of the given value. A hyphen cannot
     * stand in the name of an emoji, so it is replaced by an underscore there.
     * @param value the value of the country
     * @return the emoji type of the flag of that country, an EnumEmojis value
     */
    public static function getEmojiOfValue(value:String):String
    {
      return EMOJI_PREFIX + value.split("-").join("_");
    }
    /**
     * Returns the English names of the countries, in alphabetical order, without the
     * empty item standing in front of them in the list.
     */
    public static function getCountryNames():Array
    {
      return COUNTRY_NAMES.slice();
    }
    /**
     * Selects the country of the given value. A value no country belongs to, the empty one
     * included, selects the empty item.
     * @param value the value of the country to be selected
     * @param fireChangedEvent whether the changed event has to be dispatched, see the
     *                         ListPicker.setSelectedIndex
     */
    public function setSelectedValue(value:String, fireChangedEvent:Boolean = true):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Country setSelectedValue> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Country setSelectedValue> value: " + value, 0);
      if (application.isTraced(0)) application.trace("<" + this + " Country setSelectedValue> fireChangedEvent: " + fireChangedEvent, 0);
      setSelectedIndex(Math.max(0, getArrayValues().indexOf(value)), fireChangedEvent);
    }
    /**
     * Leaves the empty item out of the scrolling by a key: it is no country, and its text
     * would catch the first press of its own first character.
     * @param index the index of the item
     * @return true if that item is a country
     */
    override protected function isKeyJumpTarget(index:int):Boolean
    {
      return super.isKeyJumpTarget(index) && index > 0;
    }
    /**
     * Frees all listeners, events and references held by this picker.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " Country destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " Country destroy> unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher(): none.", 0);
      if (application.isTraced(0)) application.trace("<" + this + " Country destroy> free up everything: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.: nothing.", 0);
      if (application.isTraced(0)) application.trace("<" + this + " Country destroy> calling the super destroy and clearing everything.", 0);
      super.destroy();
    }
  }
}
