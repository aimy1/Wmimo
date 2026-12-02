// SPDX-License-Identifier: GPL-3.0-or-later

/// Evaluation result returned by [JavascriptRuntime].
class JsEvalResult {
  final String stringResult;
  final dynamic rawResult;
  final bool isError;

  const JsEvalResult(
    this.stringResult,
    this.rawResult, {
    this.isError = false,
  });
}

/// Pure-Dart FOSS stub runtime for F-Droid builds (eliminates JitPack prebuilt QuickJS native binaries).
abstract class JavascriptRuntime {
  Future<JsEvalResult> evaluateAsync(String code, {String? sourceUrl});
  T? convertValue<T>(JsEvalResult jsEvalResult);
  void dispose();
}

class _FdroidUnsupportedJavascriptRuntime extends JavascriptRuntime {
  @override
  Future<JsEvalResult> evaluateAsync(String code, {String? sourceUrl}) {
    throw UnsupportedError(
      'JavaScript profile patches are disabled in the F-Droid FOSS build; use YAML patches instead.',
    );
  }

  @override
  T? convertValue<T>(JsEvalResult jsEvalResult) => null;

  @override
  void dispose() {}
}

JavascriptRuntime getJavascriptRuntime() => _FdroidUnsupportedJavascriptRuntime();
