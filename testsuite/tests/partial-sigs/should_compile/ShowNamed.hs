{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module ShowNamed where

import Prelude

showTwo :: Show _a => _a -> String
showTwo x = show x
