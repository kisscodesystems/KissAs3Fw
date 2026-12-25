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
 * CountryUnitTest
 * Checks the Country component.
 *
 * MAIN FEATURES:
 * - the empty item stands first and is the selected one of a fresh picker
 * - the countries follow it in alphabetical order, with the values derived from the names
 * - every country has the emoji of its flag, and every one of those emojis exists
 * - the open list displays six items by default
 * - a country can be selected by its value, and an unknown value selects the empty item
 * - a key released on the open list goes through the countries of that character, and the
 *   empty item is left out of that
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEmojis;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import com.kisscodesystems.KissAs3Fw.ui.Country;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  import flash.display.DisplayObjectContainer;
  import flash.events.Event;
  import flash.events.KeyboardEvent;
  public class CountryUnitTest extends BaseUnitTest
  {
    // the number of the member states and of the observer states of the United Nations
    private const NUM_OF_COUNTRIES:int = 195;
    private var changedCount:int = 0;
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function CountryUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "Country";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      changedCount = 0;
      const country:Country = new Country(application);
      addTested(country);
      country.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CHANGED(), countryChanged);
      runListTests(country);
      runEmojiTests(country);
      runSelectionTests(country);
      // the open list displays six items by default, as many as asked for later
      assertEquals("NUM_OF_ELEMENTS_DEFAULT", 6, Country.NUM_OF_ELEMENTS_DEFAULT);
      const closedDh:int = country.getDh();
      country.open();
      assertTrue("isOpened after open", country.isOpened());
      const textFieldHeight:int = application.getDynamicsConfig().getTextFieldHeight(country.getTextType());
      assertTrue("the open list is as tall as six items at least", country.getDh() >= 6 * textFieldHeight);
      assertTrue("the open list is shorter than seven items", country.getDh() < 7 * textFieldHeight + closedDh);
      country.close();
      assertEquals("the closed Country is as tall as its label again", closedDh, country.getDh());
      runKeyJumpTests(country);
      country.setDw(260);
      assertEquals("getDw after setDw(260)", expectedDw(260), country.getDw());
      runBaseSpriteTests(country);
      country.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_CHANGED(), countryChanged);
      removeTested(country);
    }
    /**
     * Checks the items of the list: the empty one first, then the countries in
     * alphabetical order, with the values derived from their names.
     * @param country the tested picker
     */
    private function runListTests(country:Country):void
    {
      const labels:Array = country.getArrayLabels();
      const values:Array = country.getArrayValues();
      assertEquals("the empty item and every country are in the list", NUM_OF_COUNTRIES + 1, labels.length);
      assertEquals("as many values as labels", labels.length, values.length);
      assertEquals("the label of the empty item", EnumTextKeys.COUNTRY_SELECT(), labels[0]);
      assertEquals("the value of the empty item", "", values[0]);
      assertEquals("getCountryNames holds every country", NUM_OF_COUNTRIES, Country.getCountryNames().length);
      // the names are copied out, so the list cannot be changed through them
      Country.getCountryNames().push("Atlantis");
      assertEquals("getCountryNames returns a copy", NUM_OF_COUNTRIES, Country.getCountryNames().length);
      var sorted:int = 0;
      var capitalized:int = 0;
      var derived:int = 0;
      for (var i:int = 1; i < labels.length; i++)
      {
        if (i == 1 || String(labels[i - 1]) < String(labels[i]))
        {
          sorted++;
        }
        if (String(labels[i]).charAt(0) == String(labels[i]).charAt(0).toUpperCase())
        {
          capitalized++;
        }
        if (values[i] == String(labels[i]).toLowerCase().split(" ").join("_"))
        {
          derived++;
        }
      }
      assertEquals("the countries are in alphabetical order", NUM_OF_COUNTRIES, sorted);
      assertEquals("every name starts with an upper case letter", NUM_OF_COUNTRIES, capitalized);
      assertEquals("every value is the lower case name with underscores", NUM_OF_COUNTRIES, derived);
      assertEquals("the first country", "Afghanistan", labels[1]);
      assertEquals("the last country", "Zimbabwe", labels[NUM_OF_COUNTRIES]);
      assertEquals("the value of a name of two words", "united_states", values[labels.indexOf("United States")]);
      assertEquals("getValueOfName", "bosnia_and_herzegovina", Country.getValueOfName("Bosnia and Herzegovina"));
      assertEquals("getEmojiOfValue keeps no hyphen", EnumEmojis.flags_timor_leste(), Country.getEmojiOfValue("timor-leste"));
      assertEquals("EMOJI_PREFIX", "flags_", Country.EMOJI_PREFIX);
    }
    /**
     * Checks the flags: every country has one, every one of them is a real emoji of the
     * flags category, and they are displayed as emojis.
     * @param country the tested picker
     */
    private function runEmojiTests(country:Country):void
    {
      assertTrue("getIconsAsEmojis of a Country", country.getIconsAsEmojis());
      const flags:Array = application.getEmojiManager().getEmojiList("flags");
      assertEquals("one flag per country in the flags category", NUM_OF_COUNTRIES, flags.length);
      const values:Array = country.getArrayValues();
      var existing:int = 0;
      for (var i:int = 1; i < values.length; i++)
      {
        if (flags.indexOf(Country.getEmojiOfValue(values[i])) > -1)
        {
          existing++;
        }
      }
      assertEquals("the flag of every country is an existing emoji", NUM_OF_COUNTRIES, existing);
    }
    /**
     * Checks the selection: the empty item of a fresh picker, the selection by index and
     * by value, the flag on the button and the changed events.
     * @param country the tested picker
     */
    private function runSelectionTests(country:Country):void
    {
      const buttonLabel:TextLabel = findElementOfClass(country, TextLabel) as TextLabel;
      assertEquals("getSelectedIndex of a fresh Country", 0, country.getSelectedIndex());
      assertEquals("getSelectedValue of a fresh Country", "", country.getSelectedValue());
      assertEquals("the empty item is displayed", "Select country...", country.getText());
      assertEquals("the empty item has no flag", "", buttonLabel.getEmojiType());
      assertEquals("a fresh Country has dispatched no changed event", 0, changedCount);
      country.setSelectedValue("hungary");
      assertEquals("getSelectedValue after setSelectedValue", "hungary", country.getSelectedValue());
      assertEquals("getText after setSelectedValue", "Hungary", country.getText());
      assertEquals("the flag on the button", EnumEmojis.flags_hungary(), buttonLabel.getEmojiType());
      assertEquals("one changed event after setSelectedValue", 1, changedCount);
      country.setSelectedValue("guinea-bissau", false);
      assertEquals("a silent setSelectedValue", "Guinea-Bissau", country.getText());
      assertEquals("the flag of a name of a hyphen", EnumEmojis.flags_guinea_bissau(), buttonLabel.getEmojiType());
      assertEquals("no changed event after a silent setSelectedValue", 1, changedCount);
      country.setSelectedValue("atlantis");
      assertEquals("an unknown value selects the empty item", 0, country.getSelectedIndex());
      assertEquals("the empty item has no flag either", "", buttonLabel.getEmojiType());
      country.setSelectedIndex(country.getArrayValues().indexOf("united_kingdom"));
      assertEquals("getText after setSelectedIndex", "United Kingdom", country.getText());
      assertEquals("the flag after setSelectedIndex", EnumEmojis.flags_united_kingdom(), buttonLabel.getEmojiType());
      country.setSelectedValue("", false);
      assertEquals("the empty value selects the empty item", 0, country.getSelectedIndex());
    }
    /**
     * A key goes through the countries starting with its character and back to the first one,
     * and the empty item, the text of which starts with an s as well, is never one of them.
     * @param country the tested picker
     */
    private function runKeyJumpTests(country:Country):void
    {
      country.open();
      releaseKey("h");
      assertEquals("the first country of the h", "Haiti", getTopRowLabel(country));
      releaseKey("H");
      assertEquals("the second country of the h", "Honduras", getTopRowLabel(country));
      releaseKey("h");
      assertEquals("the third country of the h", "Hungary", getTopRowLabel(country));
      releaseKey("h");
      assertEquals("the first country of the h again", "Haiti", getTopRowLabel(country));
      releaseKey("s");
      assertEquals("the empty item is left out of the s", "Saint Kitts and Nevis", getTopRowLabel(country));
      country.close();
    }
    /**
     * Releases the key of the given character on the stage, the way the keyboard does it.
     * @param char the character of the key
     * @param ctrl true if the control key is held down together with it
     */
    private function releaseKey(char:String, ctrl:Boolean = false):void
    {
      application.stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP, true, false
        , char.charCodeAt(0), char.toUpperCase().charCodeAt(0), 0, ctrl));
    }
    /**
     * Returns the text code of the item standing in the top row of the list of the given
     * picker: the label of the button is the first label of that picker, the rows follow it.
     * @param picker the tested picker
     */
    private function getTopRowLabel(picker:DisplayObjectContainer):String
    {
      return TextLabel(findElementsOfClass(picker, TextLabel)[1]).getLabel();
    }
    /**
     * Counts the changed events of the tested picker.
     * @param e the changed event
     */
    private function countryChanged(e:Event):void
    {
      changedCount++;
    }
    /**
     * Frees everything this suite holds.
     */
    override public function destroy():void
    {
      // 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher()
      // 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.
      // 3: call the super destroy.
      super.destroy();
      // 4: every reference and value should be reset to null, 0 or false.
      changedCount = 0;
    }
  }
}
