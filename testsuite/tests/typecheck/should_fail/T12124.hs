module T12124 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Whoops = Whoops Int Int

foo :: Maybe Int
foo = return (case Whoops 1 2 of
                 Whoops a -> a
                 _ -> 0)
