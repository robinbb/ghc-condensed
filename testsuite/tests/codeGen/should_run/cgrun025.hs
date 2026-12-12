-- !!! test various I/O Requests
--
--
import Control.Monad ((>>=))
import Data.Bool (Bool(True))
import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Text.Show (shows)
import Prelude (error, maybe)
import Control.Exception
import System.Environment
import System.IO
import Debug.Trace (trace)
import Data.List (isInfixOf)
import qualified Data.List.NonEmpty as NE

main = do
    prog <- getProgName
    let !() = case "cgrun025" `isInfixOf` prog of { True -> (); _ -> error "main: unexpected value" }
    hPutStr stderr (shows prog "\n")
    args <- getArgs
    hPutStr stderr (shows args "\n")
    _path <- getEnv "PATH"
    hPutStr stderr ("GOT PATH\n")
    stdin_txt <- getContents
    putStr stdin_txt
    file_cts <- readFile (maybe (error "head: empty list") NE.head (NE.nonEmpty args))
    hPutStr  stderr file_cts
    trace "hello, trace" $
      catch (getEnv "__WURBLE__" >> return ()) (\ (_e :: SomeException) -> error "hello, error")
