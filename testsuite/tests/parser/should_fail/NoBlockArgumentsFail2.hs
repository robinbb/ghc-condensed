module NoBlockArgumentsFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad

foo :: IO ()
foo = forM [1 .. 10] \x -> print x
