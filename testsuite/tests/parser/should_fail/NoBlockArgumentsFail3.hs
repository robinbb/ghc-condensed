module NoBlockArgumentsFail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad

foo :: IO ()
foo = forM [1 .. 10] \case
  Just 3 -> print x
