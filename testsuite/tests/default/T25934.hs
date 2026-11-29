{-# LANGUAGE ExtendedDefaultRules #-}
{-# LANGUAGE NamedDefaults #-}
module T25934 where
import Data.Int (Int)
import Text.Show (Show)
import Prelude (Num)
default Num (Int)
default Show (Int)
