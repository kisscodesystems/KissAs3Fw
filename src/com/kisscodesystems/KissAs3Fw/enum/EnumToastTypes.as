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
 * EnumToastTypes.
 * The types of the toast messages of the ToastManager. These values are text keys as
 * well, so a picker of these types displays them in the language that is on.
 *
 * MAIN FEATURES:
 * - the information, the warning and the error type
 * - the type decides the emoji standing in front of the text of a toast, see the
 *   emojiOfType below
 * - the labels of these keys are in resource/label/KissAs3FwLabels.xml
 */
package com.kisscodesystems.KissAs3Fw.enum
{
  public class EnumToastTypes
  {
    /**
     * Returns the type of a toast telling something to the one using the application.
     */
    public static function TOAST_INFO():String
    {
      return "[TOAST_INFO]";
    }
    /**
     * Returns the type of a toast warning the one using the application.
     */
    public static function TOAST_WARNING():String
    {
      return "[TOAST_WARNING]";
    }
    /**
     * Returns the type of a toast telling about an error.
     */
    public static function TOAST_ERROR():String
    {
      return "[TOAST_ERROR]";
    }
    /**
     * Tells whether the given string is one of the types above.
     * @param messageType the string to be checked
     * @return true when it is a type of a toast
     */
    public static function isToastType(messageType:String):Boolean
    {
      return messageType == TOAST_INFO() || messageType == TOAST_WARNING() || messageType == TOAST_ERROR();
    }
    /**
     * Returns the emoji standing in front of the text of a toast of the given type: an
     * information source, a warning sign and a no entry sign. Anything that is not a type
     * of a toast is displayed as an information.
     * @param messageType the type of the toast, an EnumToastTypes value
     * @return the type of the emoji, an EnumEmojis value
     */
    public static function emojiOfType(messageType:String):String
    {
      if (messageType == TOAST_WARNING())
      {
        return EnumEmojis.warning_warning();
      }
      if (messageType == TOAST_ERROR())
      {
        return EnumEmojis.warning_no_entry();
      }
      return EnumEmojis.symbols_information_source();
    }
  }
}
