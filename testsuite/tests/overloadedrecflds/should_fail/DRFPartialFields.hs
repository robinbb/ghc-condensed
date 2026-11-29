{-# OPTIONS_GHC -Werror=partial-fields #-}
module DRFPartialFields where
import Data.Int (Int)
data T = MkT1 { foo :: Int } | MkT2
