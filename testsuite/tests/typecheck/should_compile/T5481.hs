{-# LANGUAGE TypeFamilies #-}
module T5481 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo a b where
    type X a
    type X _ = b
    type Y b
    type Y _ = a
