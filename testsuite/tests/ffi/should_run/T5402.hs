module Test where
import Prelude
import System.Exit
foreign export ccall hsmain :: IO ()
hsmain = exitWith (ExitFailure 42)
