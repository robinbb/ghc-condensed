module T3983_Bar where
import Prelude
import Control.Exception

type Assertion = IO ()

data X = X String deriving (Show)

instance Exception X

throwX = throw . X

catchX action = do { _ <- action; return True; } `catches` [Handler (\(X _) -> return False)]