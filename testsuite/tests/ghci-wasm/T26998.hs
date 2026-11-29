import Prelude  -- prelude-imports: no dump; list the names by hand
main :: IO ()
main = pure ()

foreign export javascript "my_main" main :: IO ()
