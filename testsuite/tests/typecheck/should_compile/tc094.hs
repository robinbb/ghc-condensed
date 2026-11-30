module ShouldSucceed where

import Prelude (fromInteger)

import Prelude (RealFrac(truncate))

-- From a bug report by Sven Panne.

foo = bar
   where bar = \_ -> (truncate boing, truncate boing)
         boing = 0
