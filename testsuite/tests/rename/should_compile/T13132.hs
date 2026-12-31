module Bug where

import Prelude

newtype ContT r m a = ContT { runContT :: (a -> m r) -> m r }

foo bar baz = (`runContT` bar . baz)
