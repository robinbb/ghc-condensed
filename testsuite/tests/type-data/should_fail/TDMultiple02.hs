{-# LANGUAGE TypeData #-}
module TDMultiple02 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data P = MkP
type data Prom = P -- type P is multiply defined
