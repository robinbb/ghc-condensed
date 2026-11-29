import Control.Monad (Monad(return))
import Prelude (seq)
import T12076a
main = f `seq` return ()
