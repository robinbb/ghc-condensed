{-# LANGUAGE TypeFamilies #-} 

-- This one produced a Lint error in GHC 7.4 and 7.6

module Foo where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (length)
import Data.Int (Int)
import Prelude (error)

type family F a

class C b where {}

foo :: a -> F a
foo _x = error "urk"

h :: (b -> ()) -> Int
h = error "urk"

f = h (\x -> let _g :: C (F a) => a -> Int
                 _g y = length [x, foo y]
             in ())

