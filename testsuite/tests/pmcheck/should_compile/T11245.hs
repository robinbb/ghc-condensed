module T11245 where


import Control.Monad ((>>))

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import System.IO (print)
import Prelude (odd)

foo x = do
  let a | Just i <- x
        , odd i
        = True

        | Nothing <- x
        = False

  print x
  print a
