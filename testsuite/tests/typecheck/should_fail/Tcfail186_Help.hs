module Tcfail186_Help where

import Prelude (fromInteger)

import Data.Int (Int)

type PhantomSyn a  = Int

f = (\_ -> 2) :: PhantomSyn a -> Int
