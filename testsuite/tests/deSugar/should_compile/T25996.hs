import Prelude
main :: IO ()
main = do
  pure ()
  where
    _biz :: IO ()
    _biz = do
      pure (10 :: Integer)
      pure ()

_biz' :: IO ()
_biz' = do
  pure (10 :: Integer)
  pure ()
