import Prelude
import System.IO
import FinalizerExceptionHandler

main :: IO ()
main = do
  setFinalizerExceptionHandler printToStderrFinalizerExceptionHandler
  hPutStr stdout "hello"

