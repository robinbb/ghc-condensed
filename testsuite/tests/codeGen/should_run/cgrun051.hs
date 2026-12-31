
module Main where

import Prelude

data T1         -- No constructors
data T2 = T2 !T1 Int

main = T2 (error "OK") 1 `seq` print 1

-- We should hit the (error "OK") case
