import Control.Monad ((>>=), (>>))
import Data.List ((++))
import Data.Either (Either(Left, Right))
import System.IO (putStrLn)
import GHCi.ObjLink

library_name = "libfoo_script_T2615.so" -- this is really a linker script

main = do
  initObjLinker RetainCAFs
  result <- loadDLLs [library_name]
  case result of
    Right _ -> putStrLn (library_name ++ " loaded successfully")
    Left x  -> putStrLn ("error: " ++ x)
