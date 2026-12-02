module TestUtil (TestCase, (~:), runSuite) where

import System.Exit (exitFailure)

type TestCase = (String, Bool)

(~:) :: String -> Bool -> TestCase
name ~: cond = (name, cond)
infix 1 ~:

runSuite :: String -> [TestCase] -> IO ()
runSuite label cases = do
  let failures = [name | (name, ok) <- cases, not ok]
  if null failures
    then putStrLn (label ++ ": ALL " ++ show (length cases) ++ " PASSED")
    else do
      putStrLn (label ++ ": FAILED (" ++ show (length failures) ++ "/" ++ show (length cases) ++ "):")
      mapM_ (\f -> putStrLn ("  - " ++ f)) failures
      exitFailure
