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
 * EnumAppEnvs.
 * The environments this application can run in. The environment is not a displayed
 * value: it tells the application which backend it has to work with.
 *
 * MAIN FEATURES:
 * - the development, the test and the production environment
 * - these values are not text keys, so they are never displayed to anybody
 * - the environment of an application is told by the end of the id of it in the
 *   application descriptor, see the appEnvOfAppId
 */
package com.kisscodesystems.KissAs3Fw.enum
{
  public class EnumAppEnvs
  {
    /**
     * Returns the name of the development environment.
     */
    public static function appEnvDev():String
    {
      return "appEnvDev";
    }
    /**
     * Returns the name of the test environment.
     */
    public static function appEnvTst():String
    {
      return "appEnvTst";
    }
    /**
     * Returns the name of the production environment.
     */
    public static function appEnvPrd():String
    {
      return "appEnvPrd";
    }
    /**
     * Returns the environment an application id belongs to. The end of that id tells it,
     * whatever the case of its letters is: an id ending with "lcal" or "dev" is a development
     * one, an id ending with "test" or "tst" is a test one, and every other id is a
     * production one. An id that is missing is a production one as well, so nothing
     * unknown can ever be a development or a test application.
     * @param appId the id of the application, as written in its application descriptor
     */
    public static function appEnvOfAppId(appId:String):String
    {
      const id:String = appId == null ? "" : appId.toLowerCase();
      if (endsWith(id, "lcal") || endsWith(id, "dev"))
      {
        return appEnvDev();
      }
      if (endsWith(id, "test") || endsWith(id, "tst"))
      {
        return appEnvTst();
      }
      return appEnvPrd();
    }
    /**
     * Tells whether a string ends with another one.
     * @param str the string to be checked
     * @param end the end that string is checked for
     */
    private static function endsWith(str:String, end:String):Boolean
    {
      return str.length >= end.length && str.substr(str.length - end.length) == end;
    }
  }
}
