module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype ContT r m a = ContT { runContT :: (a -> m r) -> m r }
newtype ContT2 r m a = ContT2 { runContT :: (a -> m r) -> m r }

foo bar baz = (`runContT` bar . baz)

woo x y = (`runContT` x `y` x)
