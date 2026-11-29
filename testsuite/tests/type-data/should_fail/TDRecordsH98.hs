{-# LANGUAGE TypeData #-}
module TDRecordsH98 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type data Record a = Cons { field :: a }
