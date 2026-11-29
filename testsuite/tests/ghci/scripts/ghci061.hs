import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Data.String (String)
import System.IO (IO)
two_args :: [String] -> IO String
two_args _ = return "two_args> "

three_args :: [String] -> Int -> IO String
three_args _ _ = return $ "three_args> "
