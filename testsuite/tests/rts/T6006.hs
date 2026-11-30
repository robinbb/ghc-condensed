module F where
import Control.Monad ((>>))
import Control.Monad (Monad((>>=)))
import System.IO (IO, print)
import System.Environment

foreign export ccall f :: IO ()
f = do
  getProgName >>= print
  getArgs >>= print
