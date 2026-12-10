using Tizen.Flutter.Embedding;

namespace Runner
{
    public class App : FlutterApplication
    {
        protected override void OnCreate()
        {
            // Rust dlopen/FRB setup contains synchronous FFI. Keep the Dart UI
            // isolate off Tizen's app-framework thread so a slow native call
            // cannot block app-control handling and trip the launch watchdog.
            UIThreadPolicy = FlutterUIThreadPolicy.RunOnSeparateThread;
            base.OnCreate();

            GeneratedPluginRegistrant.RegisterPlugins(this);
        }

        static void Main(string[] args)
        {
            var app = new App();
            app.Run(args);
        }
    }
}
