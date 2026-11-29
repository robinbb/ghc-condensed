module NoBlockArgumentsFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad

foo :: IO ()
foo = when True do
  return ()
