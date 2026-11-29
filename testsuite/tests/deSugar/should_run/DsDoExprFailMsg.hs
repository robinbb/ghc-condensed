import Control.Monad (Monad(return))
main = do
  (x:xs) <- return []
  return ()
