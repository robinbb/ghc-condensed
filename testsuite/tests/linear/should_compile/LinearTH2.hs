{-# LANGUAGE LinearTypes, TemplateHaskell #-}
module LinearTH2 where

import Prelude

x1 = [t|forall p. Int %p -> Int|]
