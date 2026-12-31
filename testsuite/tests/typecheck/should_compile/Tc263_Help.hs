
module Tc263_Help where

import Prelude

class C a b where foo :: (a,b)

instance {-# INCOHERENT #-} C [Int] b where foo = undefined
