
module Tc263_Help where

import Data.Int (Int)
import Prelude (undefined)

class C a b where foo :: (a,b)

instance {-# INCOHERENT #-} C [Int] b where foo = undefined
