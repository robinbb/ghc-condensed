--------------------------------------------------------------------------------
-- For Unix-like operating systems, such as macOS, that provide the open
-- application on the PATH.
--------------------------------------------------------------------------------

module Web.Browser.OS
  ( openBrowser
  ) where

import Data.Bool (Bool)
import Data.String (String)
import System.IO (IO)

import Utils ( openBrowserWith )

-- https://ss64.com/mac/open.html
openBrowser ::
     String
     -- ^ URL
  -> IO Bool
openBrowser url = openBrowserWith "open" [url]
