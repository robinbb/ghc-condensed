module T3983_Bar where
import Control.Monad ((>>))
import Data.Bool (Bool(False, True))
import Data.Function ((.))
import Control.Monad (Monad(return))
import Data.String (String)
import Text.Show (Show)
import System.IO (IO)
import Data.Dynamic
import Control.Exception
import Control.Monad (unless)

type Assertion = IO ()

data X = X String deriving (Show, Typeable)

instance Exception X

throwX = throw.X

catchX action = do { action; return True; } `catches` [Handler (\(X _) -> return False)]