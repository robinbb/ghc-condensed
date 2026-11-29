{-# LANGUAGE TypeApplications #-}
module ClassDefaultInHsBootA3 where

import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))

import ClassDefaultInHsBootA1
import ClassDefaultInHsBootA2

asdf :: String
asdf = show $ def @I
