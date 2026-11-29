module T7164 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo m where
    herp :: (a -> a) -> m b -> m b
    derp :: m a

derp :: Int
derp = 123
