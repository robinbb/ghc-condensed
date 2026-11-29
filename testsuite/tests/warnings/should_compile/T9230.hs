module T9230 where

import Control.Monad (Monad(return))

test :: Monad m => m ()
test = do
	return ()
