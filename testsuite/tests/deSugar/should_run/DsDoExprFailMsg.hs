import Control.Monad (fail, (>>=))
import Control.Monad (Monad(return))
main = do
  (_:_) <- return []
  return ()
