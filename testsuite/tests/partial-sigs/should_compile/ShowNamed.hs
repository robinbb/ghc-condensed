{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module ShowNamed where

import Data.String (String)
import Text.Show (Show(show))

showTwo :: Show _a => _a -> String
showTwo x = show x
