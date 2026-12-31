
module T5935 where

import Prelude

data SList a where
  SNil :: SList '[]

x :: SList ('[] :: [Bool])
x = SNil
