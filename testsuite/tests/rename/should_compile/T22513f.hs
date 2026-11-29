module T22513f where

import Data.Proxy
import Prelude (id)  -- in scope on purpose: the warning below is about it

p :: () -> forall (a :: id). Proxy a
p () = Proxy