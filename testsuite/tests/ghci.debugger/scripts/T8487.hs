import Control.Monad ((>>=))
import Data.Either (Either(Left, Right))
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (error)
import Control.Exception

f = do
  ma <- try $ evaluate a
  x <- case ma of
    Right str -> return a
    Left  err -> return $ show (err :: SomeException)
  putStrLn x
  where
    a :: String
    a = error "hi"
