import Prelude  -- prelude-imports: no dump; list the names by hand
import MyLib
import Distribution.Simple
main = do
  putStrLn $ "Setup: " ++ vers
  defaultMain
