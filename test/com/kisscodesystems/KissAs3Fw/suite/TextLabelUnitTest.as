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
 * TextLabelUnitTest
 * Checks the TextLabel component.
 *
 * MAIN FEATURES:
 * - the label, the text type and the icon of the label
 * - the dimensions come from the content and from the maximum width
 * - the padding of the application stands around a label by default, so it is as big as
 *   a button of the same text, it follows the changes of that padding, and it can be
 *   switched off
 */
package com.kisscodesystems.KissAs3Fw.suite
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEmojis;
  import com.kisscodesystems.KissAs3Fw.enum.EnumIcons;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextTypes;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonText;
  import com.kisscodesystems.KissAs3Fw.ui.TextLabel;
  import com.kisscodesystems.KissAs3Ut.BaseUnitTest;
  import com.kisscodesystems.KissAs3Ut.UnitTestReport;
  public class TextLabelUnitTest extends BaseUnitTest
  {
    /**
     * Constructs the suite.
     * @param applicationRef the main application reference
     * @param reportRef the report every assertion result goes into
     */
    public function TextLabelUnitTest(applicationRef:Application, reportRef:UnitTestReport):void
    {
      super(applicationRef, reportRef);
    }
    /**
     * Returns the name of this suite.
     */
    override public function getName():String
    {
      return "TextLabel";
    }
    /**
     * Runs the assertions of this suite.
     */
    override public function run():void
    {
      const textLabel:TextLabel = new TextLabel(application);
      addTested(textLabel);
      assertNotNull("getBaseTextField", textLabel.getBaseTextField());
      // the label is stored as it has been given, a text without a key is displayed as it is
      textLabel.setLabel("Kiss Code Systems");
      assertEquals("getLabel after setLabel", "Kiss Code Systems", textLabel.getLabel());
      assertEquals("the text of the base text field"
        , "Kiss Code Systems", textLabel.getBaseTextField().getText());
      // the text type is delegated to the base text field
      textLabel.setType(EnumTextTypes.TEXT_TYPE_DARK());
      assertEquals("getType after setType", EnumTextTypes.TEXT_TYPE_DARK(), textLabel.getType());
      assertEquals("the type of the base text field"
        , EnumTextTypes.TEXT_TYPE_DARK(), textLabel.getBaseTextField().getType());
      // a label without an icon has no icon object at all
      assertEquals("getIconType without an icon", "", textLabel.getIconType());
      assertNull("getIcon without an icon", textLabel.getIcon());
      const dwWithoutIcon:int = textLabel.getDw();
      textLabel.setIcon(EnumIcons.switchon());
      assertEquals("getIconType after setIcon", EnumIcons.switchon(), textLabel.getIconType());
      assertNotNull("getIcon after setIcon", textLabel.getIcon());
      assertTrue("the label with an icon is wider", textLabel.getDw() > dwWithoutIcon);
      textLabel.destIcon();
      assertEquals("getIconType after destIcon", "", textLabel.getIconType());
      assertNull("getIcon after destIcon", textLabel.getIcon());
      assertEquals("the width after destIcon", dwWithoutIcon, textLabel.getDw());
      // an empty icon type is refused
      textLabel.setIcon("");
      assertEquals("getIconType after setIcon with an empty type", "", textLabel.getIconType());
      assertNull("getIcon after setIcon with an empty type", textLabel.getIcon());
      // an emoji stands in the same slot as an icon, they are exclusive to each other
      assertEquals("getEmojiType without an emoji", "", textLabel.getEmojiType());
      textLabel.setEmoji(EnumEmojis.hands_thumbsup());
      assertEquals("getEmojiType after setEmoji", EnumEmojis.hands_thumbsup(), textLabel.getEmojiType());
      assertEquals("getIconType after setEmoji", "", textLabel.getIconType());
      assertNotNull("getIcon after setEmoji", textLabel.getIcon());
      assertTrue("the label with an emoji is wider", textLabel.getDw() > dwWithoutIcon);
      textLabel.setIcon(EnumIcons.switchon());
      assertEquals("getEmojiType after a setIcon of an emoji label", "", textLabel.getEmojiType());
      textLabel.destIcon();
      assertEquals("getEmojiType after destIcon", "", textLabel.getEmojiType());
      // an empty emoji type is refused
      textLabel.setEmoji("");
      assertEquals("getEmojiType after setEmoji with an empty type", "", textLabel.getEmojiType());
      assertNull("getIcon after setEmoji with an empty type", textLabel.getIcon());
      // the dimensions of a text label can not be set from the outside
      const dwBefore:int = textLabel.getDw();
      const dhBefore:int = textLabel.getDh();
      textLabel.setDw(500);
      assertEquals("getDw is not changed by setDw", dwBefore, textLabel.getDw());
      textLabel.setDh(500);
      assertEquals("getDh is not changed by setDh", dhBefore, textLabel.getDh());
      textLabel.setDwh(500, 500);
      assertEquals("getDw is not changed by setDwh", dwBefore, textLabel.getDw());
      assertEquals("getDh is not changed by setDwh", dhBefore, textLabel.getDh());
      // a long label is kept inside the maximum width
      textLabel.setLabel("Kiss Code Systems Kiss Code Systems Kiss Code Systems Kiss Code Systems");
      textLabel.setMaxWidth(120, true);
      assertTrue("the width is not greater than the maximum width", textLabel.getDw() <= 120);
      assertTrue("the multiline label is higher than one line", textLabel.getDh() > dhBefore);
      runBaseSpriteTests(textLabel);
      removeTested(textLabel);
      runMaxWidthWithIconTests();
      runPaddingTests();
    }
    /**
     * Checks that the text of a label with a leading icon or emoji stays inside the maximum
     * width: the text field stands after the whole leading slot (the icon with its margins),
     * so its real width, and not only the width it reports, is the rest of the maximum
     * width. An icon set or dropped after the maximum width is followed as well.
     */
    private function runMaxWidthWithIconTests():void
    {
      const long:String = "Kiss Code Systems Kiss Code Systems Kiss Code Systems Kiss Code Systems";
      const max:int = 150;
      // the icon first, then the maximum width, in one line
      const iconFirst:TextLabel = new TextLabel(application);
      addTested(iconFirst);
      iconFirst.setLabel(long);
      iconFirst.setIcon(EnumIcons.switchon());
      iconFirst.setMaxWidth(max, false);
      assertEquals("the label with an icon is as wide as its maximum width", max, iconFirst.getDw());
      assertTextInside("an icon set before the maximum width", iconFirst, max);
      assertTrue("the text stands after the icon", iconFirst.getBaseTextField().x >= iconFirst.getIcon().x + iconFirst.getIcon().getDw());
      // the icon dropped: the text takes the whole maximum width again
      iconFirst.destIcon();
      assertTextInside("the icon dropped", iconFirst, max);
      assertEquals("the text takes the whole maximum width without an icon and the padding"
        , max - 2 * application.getDynamicsConfig().getAppPadding(), int(iconFirst.getBaseTextField().width));
      removeTested(iconFirst);
      // the maximum width first, then the icon (the header of a widget, for example)
      const iconAfter:TextLabel = new TextLabel(application);
      addTested(iconAfter);
      iconAfter.setLabel(long);
      iconAfter.setMaxWidth(max, false);
      iconAfter.setIcon(EnumIcons.switchon());
      assertEquals("the label with an icon set later is as wide as its maximum width", max, iconAfter.getDw());
      assertTextInside("an icon set after the maximum width", iconAfter, max);
      // an emoji stands in the same slot
      iconAfter.setEmoji(EnumEmojis.hands_thumbsup());
      assertTextInside("an emoji in the slot", iconAfter, max);
      // another text type means a slot of another size
      iconAfter.setType(EnumTextTypes.TEXT_TYPE_DARK());
      assertTextInside("another text type", iconAfter, max);
      removeTested(iconAfter);
      // more lines
      const multiline:TextLabel = new TextLabel(application);
      addTested(multiline);
      multiline.setLabel(long);
      multiline.setIcon(EnumIcons.switchon());
      multiline.setMaxWidth(max, true);
      assertTextInside("a multiline label with an icon", multiline, max);
      assertTrue("the multiline label with an icon breaks its text", multiline.getBaseTextField().numLines > 1);
      assertEquals("the multiline label is as tall as its text at least"
        , Math.max(int(multiline.getBaseTextField().height), multiline.getDh()), multiline.getDh());
      removeTested(multiline);
    }
    /**
     * Checks the padding standing around a label: it is on by default and makes a label as
     * big as a button of the same text, it can be switched off, and a label carrying it
     * follows every change of the padding of the application.
     */
    private function runPaddingTests():void
    {
      const padding:int = application.getDynamicsConfig().getAppPadding();
      const label:TextLabel = new TextLabel(application);
      addTested(label);
      assertTrue("getPaddingEnabled of a fresh label", label.getPaddingEnabled());
      // a button holds a label of the mid text type and of no padding of its own, and it
      // leaves the padding around that label by itself
      label.setType(EnumTextTypes.TEXT_TYPE_MID());
      label.setLabel("Kiss Code Systems");
      const buttonText:ButtonText = new ButtonText(application);
      addTested(buttonText);
      buttonText.setLabel("Kiss Code Systems");
      assertEquals("a label of padding is as wide as a button of the same text", buttonText.getDw(), label.getDw());
      assertEquals("a label of padding is as tall as a button of the same text", buttonText.getDh(), label.getDh());
      assertEquals("the text stands one padding away from the left edge", padding, int(label.getBaseTextField().x));
      removeTested(buttonText);
      const paddedDw:int = label.getDw();
      const paddedDh:int = label.getDh();
      label.setPaddingEnabled(false);
      assertFalse("getPaddingEnabled after setPaddingEnabled(false)", label.getPaddingEnabled());
      assertEquals("the width without the padding", paddedDw - 2 * padding, label.getDw());
      assertEquals("the height without the padding", paddedDh - 2 * padding, label.getDh());
      assertEquals("the text stands at the left edge without the padding", 0, int(label.getBaseTextField().x));
      // a label of no padding is left alone by a change of the padding of the application
      application.getDynamicsConfig().setAppPadding(padding + 3);
      assertEquals("the height without the padding after a padding change", paddedDh - 2 * padding, label.getDh());
      label.setPaddingEnabled(true);
      assertTrue("getPaddingEnabled after setPaddingEnabled(true)", label.getPaddingEnabled());
      assertEquals("the height with the changed padding", paddedDh + 6, label.getDh());
      application.getDynamicsConfig().setAppPadding(padding);
      assertEquals("the height follows the padding changed back", paddedDh, label.getDh());
      assertEquals("the width follows the padding changed back", paddedDw, label.getDw());
      // the icon stands inside the padding as well
      label.setIcon(EnumIcons.switchon());
      assertTrue("the icon stands inside the padding", label.getIcon().x >= padding && label.getIcon().y >= padding);
      removeTested(label);
    }
    /**
     * Asserts that the real right edge of the text field of the given label stands inside
     * the given maximum width.
     * @param message the message of the assertion
     * @param textLabel the label
     * @param max the maximum width of that label
     */
    private function assertTextInside(message:String, textLabel:TextLabel, max:int):void
    {
      const right:int = Math.ceil(textLabel.getBaseTextField().x + textLabel.getBaseTextField().width);
      assertTrue(message + ": the text ends at " + right + ", inside " + max, right <= max);
    }
  }
}
