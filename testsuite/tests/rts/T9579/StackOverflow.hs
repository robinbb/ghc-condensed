import Prelude  -- prelude-imports: no dump; list the names by hand
main :: IO ()
main = main' ()
  where
    main' _ = main >> main' ()
