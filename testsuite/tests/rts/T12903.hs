import Control.Monad (fail, (>>=), (>>))
import Data.Function (($))
import Control.Monad ((=<<))
import Control.Exception
import System.IO
import System.Posix
import Prelude (error)

main = do
  (pout1, pin1) <- createPipe
  (pout2, _) <- createPipe
  pid <- forkProcess $ do
           hdl <- fdToHandle pin1
           hSetBuffering hdl LineBuffering
           handle (\case UserInterrupt{} -> hPutStrLn hdl "caught"
                         _ -> error "main: unexpected value")
                  $ do hPutStrLn hdl "registered"
                       hdl2 <- fdToHandle pout2
                       putStrLn =<< hGetLine hdl2
  hdl <- fdToHandle pout1
  hSetBuffering hdl LineBuffering
  "registered" <- hGetLine hdl
  signalProcess sigINT pid
  putStrLn =<< hGetLine hdl
