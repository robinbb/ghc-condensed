import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Wasm.Prim

foreign export javascript "main"
  main :: IO ()

main :: IO ()
main = print isJSFFIUsed
