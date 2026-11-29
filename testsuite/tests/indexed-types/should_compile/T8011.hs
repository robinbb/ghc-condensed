module T8011( clean )  where

import Data.List (filter)
import Data.Function ((.))
import Data.String (String)
import Text.Show (Show(show))

import Data.Char (isAlphaNum)
import Data.List (dropWhile)
import T8011a ( ToURL(URLT, toURL) )

clean :: (ToURL url, Show (URLT url)) => url -> String
clean = filter isAlphaNum . show . toURL
