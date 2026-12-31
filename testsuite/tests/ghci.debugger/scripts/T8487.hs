import Prelude
import Control.Exception

f = do
  ma <- try $ evaluate a
  x <- case ma of
    Right _ -> return a
    Left  err -> return $ show (err :: SomeException)
  putStrLn x
  where
    a :: String
    a = error "hi"
