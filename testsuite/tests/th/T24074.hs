{-# LANGUAGE TemplateHaskell #-}
module T24074 where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

class A a

$( [d| instance {-# OVERLAPS #-} A Int |] )
$( [d| instance {-# OVERLAPPABLE #-} A Bool |] )
$( [d| instance {-# OVERLAPPING #-} A () |] )
$( [d| instance {-# INCOHERENT #-} A Char |] )
