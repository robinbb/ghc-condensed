
import Control.Monad ((>>=))
import Data.List ((++))
import Data.Function ((.))
import Control.Monad (mapM_)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import System.Environment

main :: IO ()
main = do args <- getArgs
          mapM_ (putStrLn . f) args

f :: String -> String
f str = "Arg: " ++ show str

