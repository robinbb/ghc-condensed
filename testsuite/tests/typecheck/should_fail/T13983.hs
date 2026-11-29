module T13983 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

type Wat = forall (a :: k). Proxy a
