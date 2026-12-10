var builder = WebApplication.CreateBuilder(args);

// Add services to the container.
builder.Services.AddControllersWithViews();
builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromHours(4);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});
builder.Services.AddSingleton<DSWI_GENERALUZ.Data.ConexionBD>();
builder.Services.AddScoped<DSWI_GENERALUZ.Data.IProductoRepositorio, DSWI_GENERALUZ.Data.ProductoRepositorio>();
builder.Services.AddScoped<DSWI_GENERALUZ.Data.IUsuarioRepositorio, DSWI_GENERALUZ.Data.UsuarioRepositorio>();
builder.Services.AddScoped<DSWI_GENERALUZ.Data.IMensajeRepositorio, DSWI_GENERALUZ.Data.MensajeRepositorio>();
builder.Services.AddScoped<DSWI_GENERALUZ.Data.IVentaRepositorio, DSWI_GENERALUZ.Data.VentaRepositorio>();
builder.Services.AddScoped<DSWI_GENERALUZ.Data.IDevolucionRepositorio, DSWI_GENERALUZ.Data.DevolucionRepositorio>();

var app = builder.Build();

// Configure the HTTP request pipeline.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
    // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseRouting();
app.UseSession();

app.UseAuthorization();

app.MapStaticAssets();

app.MapControllers();
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=PublicPage}/{action=Index}/{id?}")
    .WithStaticAssets();


app.Run();
