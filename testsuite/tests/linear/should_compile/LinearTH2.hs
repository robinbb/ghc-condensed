{-# LANGUAGE LinearTypes, TemplateHaskell #-}
module LinearTH2 where

import Data.Int (Int)

x1 = [t|forall p. Int %p -> Int|]
