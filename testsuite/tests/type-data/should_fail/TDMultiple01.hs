{-# LANGUAGE TypeData #-}
module TDMultiple01 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data P = MkP
type data Prom = P -- P is multiply defined
