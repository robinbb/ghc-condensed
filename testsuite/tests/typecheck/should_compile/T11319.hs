
-- Sept 16: this compiles again now, because I've weakened
--          impredicative instantiation a lot

module T11319 where

import Prelude

f :: Monad m => m (Maybe a)
f = return Nothing
