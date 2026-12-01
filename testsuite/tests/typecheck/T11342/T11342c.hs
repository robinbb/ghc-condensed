
module T11342c where

import Data.Typeable

x :: TypeRep
x = typeRep (Proxy :: Proxy 'x')
