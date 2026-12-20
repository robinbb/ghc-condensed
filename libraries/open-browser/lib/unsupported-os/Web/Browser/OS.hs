--------------------------------------------------------------------------------
-- For unsupported operating systems
--------------------------------------------------------------------------------

module Web.Browser.OS
  ( openBrowser
  ) where

import Data.Bool (Bool)
import Data.String (String)
import System.IO (IO)

openBrowser ::
     String
     -- ^ URL
  -> IO Bool
openBrowser = const (pure False) -- Operation never succeeds
