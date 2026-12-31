module Tcfail186_Help where

import Prelude

type PhantomSyn a  = Int

f = (\_ -> 2) :: PhantomSyn a -> Int
