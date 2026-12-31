{-# OPTIONS_GHC -Werror=partial-fields #-}
module DRFPartialFields where
import Prelude
data T = MkT1 { foo :: Int } | MkT2
