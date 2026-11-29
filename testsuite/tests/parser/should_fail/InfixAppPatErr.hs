import Prelude  -- prelude-imports: no dump; list the names by hand
main = do
  f $ do
    a <- return 3
      c <- do
      return 5
