import Control.Monad (Monad(return))
import System.IO (IO)
import Prelude (undefined)
import Control.Exception
import Control.DeepSeq
main = evaluate (('a' : undefined) `deepseq` return () :: IO ())
